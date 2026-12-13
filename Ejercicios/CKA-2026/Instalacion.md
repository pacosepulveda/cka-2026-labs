# Instalación base CKA — versión de ensayo diciembre 2026

Esta guía de trabajo reproduce la combinación instalada en tres EC2 de Ubuntu 22.04.5. Validación inicial y red multinodo PASS; reinicio posterior al join y complementos pendientes. Véase evidencias del ensayo (documento interno del instructor). No usar en producción. No ejecutar en un nodo con clúster existente. El script común consolida comandos del ensayo; su ejecución íntegra como script no se ha probado independientemente.

## Topología

Tres instancias t3.medium, 30 GB, IPv4 privadas de ejemplo 10.0.0.100/101/102. Nombres kubernetes-master, kubernetes-worker1, kubernetes-worker2. SSH restringido; Security Groups permiten tráfico entre nodos del mismo alumno (incluidos TCP 6443 y 10250, UDP 4789 y NodePort en prácticas). No abrir API a Internet. Confirmar que no hay solapamiento de CIDR de VPC, Pod 192.168.0.0/16 y Service 10.96.0.0/12.

## Preparación manual de los nodos

Este es el procedimiento principal de M02: ejecutar cada bloque, entender su objetivo y comprobar el resultado antes de continuar. No pegar todos los bloques como un único script.

- MASTER y WORKER1: realizar la preparación manual si los nodos están limpios.
- WORKER2: la preparación común debe estar completada antes de M00. Si ya pasó por Docker y Compose, **no repetir la instalación ni regenerar containerd**; verificar la transición de M00 y la configuración efectiva.
- Si un nodo se entregó preconfigurado, inspeccionar su estado y explicar los pasos correspondientes; no reinstalar sobre él.

### 1. Inventario y precondiciones

En cada nodo, desde la raíz de la copia local:

```bash
bash scripts/preflight-node.sh
hostname -s
cat /etc/os-release
dpkg --print-architecture
swapon --show
stat -fc %T /sys/fs/cgroup
```

Esperamos Ubuntu 22.04 amd64, swap desactivada y cgroup2fs. Comprobar IP privada, recursos y ausencia de clúster previo. Para un nodo limpio, comprobar también que no existe configuración de containerd ni runtime instalado:

```bash
ls -ld /etc/kubernetes /etc/containerd/config.toml 2>/dev/null || true
dpkg-query -W docker.io docker-ce containerd containerd.io 2>/dev/null || true
```

Si hay runtime o configuración previa, detenerse y revisar con el instructor; no sobrescribir ni borrar. Si hay swap activa, no continuar hasta corregirla de manera autorizada, incluida su configuración persistente. No actualizar el kernel ni realizar un upgrade general del sistema.

### 2. Identidad del nodo

En el nodo limpio correspondiente, ejecutar **solo** el comando de su rol:

```bash
# MASTER
sudo hostnamectl set-hostname kubernetes-master
# WORKER1 (ejecutar solo en worker1)
# sudo hostnamectl set-hostname kubernetes-worker1
# WORKER2 (solo si está limpio, antes de M00)
# sudo hostnamectl set-hostname kubernetes-worker2
```

```bash
hostnamectl --static
ip -br -4 addr
```

Cada nodo debe tener un nombre único y la IP asignada a su entorno. No modificar el nombre de un worker ya preparado sin revisar su estado.

### 3. Repositorios de paquetes y firmas

Instalar herramientas para acceder a los repositorios y verificar sus firmas:

```bash
sudo apt-get update
sudo apt-get -o DPkg::Lock::Timeout=120 install -y ca-certificates curl gpg apt-transport-https
sudo install -m 0755 -d /etc/apt/keyrings
```

Configurar el repositorio de Docker para obtener **containerd.io**, no Docker Engine:

```bash
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo 'deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu jammy stable' | sudo tee /etc/apt/sources.list.d/docker.list
```

Configurar el repositorio de Kubernetes para la versión menor 1.36:

```bash
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.36/deb/Release.key | sudo gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.36/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
apt-cache policy containerd.io kubeadm kubelet kubectl kubernetes-cni
```

La clave de cada repositorio se utiliza mediante signed-by. Comprobar la disponibilidad de las versiones exactas del bloque 5; detenerse ante errores de descarga o firma, sin desactivar las comprobaciones de APT.

### 4. Kernel y red

Cargar los módulos necesarios para el runtime y la red VXLAN de Calico y mantener su carga tras reiniciar:

```bash
printf '%s\n' overlay br_netfilter vxlan | sudo tee /etc/modules-load.d/kubernetes.conf
sudo modprobe overlay
sudo modprobe br_netfilter
sudo modprobe vxlan
lsmod | grep -E 'overlay|br_netfilter|vxlan'
```

Configurar el forwarding IPv4 y el procesamiento de tráfico bridge previsto en el laboratorio:

```bash
sudo tee /etc/sysctl.d/99-kubernetes.conf <<'EOF'
net.bridge.bridge-nf-call-iptables = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward = 1
EOF
sudo sysctl -p /etc/sysctl.d/99-kubernetes.conf
sysctl net.ipv4.ip_forward net.bridge.bridge-nf-call-iptables net.bridge.bridge-nf-call-ip6tables
```

Esperamos 1 en los tres parámetros. No cambiar el firewall ni elegir iptables legacy preventivamente.

### 5. Runtime y herramientas de Kubernetes

Simular la instalación y revisar las dependencias, sin instalar todavía:

```bash
sudo apt-get -s install containerd.io=2.3.6-1~ubuntu.22.04~jammy kubeadm=1.36.8-1.1 kubelet=1.36.8-1.1 kubectl=1.36.8-1.1 kubernetes-cni=1.9.1-1.1
```

Si la simulación confirma las versiones y no elimina paquetes inesperados, instalar y bloquear las versiones:

```bash
sudo apt-get -o DPkg::Lock::Timeout=120 install -y containerd.io=2.3.6-1~ubuntu.22.04~jammy kubeadm=1.36.8-1.1 kubelet=1.36.8-1.1 kubectl=1.36.8-1.1 kubernetes-cni=1.9.1-1.1
sudo apt-mark hold containerd.io kubeadm kubelet kubectl kubernetes-cni
apt-mark showhold
containerd --version
kubeadm version -o short
kubectl version --client
```

containerd ejecutará los contenedores; kubelet es el agente del nodo; kubeadm inicializa e incorpora nodos; kubectl es el cliente de la API. kubernetes-cni aporta binarios de plugins, pero no instala Calico ni configura aún la red del clúster. No instalar dockerd en MASTER ni WORKER1.

### 6. Configuración de containerd

Solo en un nodo limpio cuya configuración se ha autorizado a inicializar:

```bash
sudo mkdir -p /etc/containerd
sudo containerd config default | sudo tee /etc/containerd/config.toml >/dev/null
sudo grep -n SystemdCgroup /etc/containerd/config.toml
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' /etc/containerd/config.toml
sudo grep -n SystemdCgroup /etc/containerd/config.toml
sudo systemctl enable --now containerd
sudo systemctl restart containerd
sudo systemctl is-active containerd
sudo containerd config dump | grep -E 'SystemdCgroup|sandbox ='
```

SystemdCgroup=true debe corresponder al runtime CRI que utilizará kubelet; ambos deben emplear systemd. Comprobar que el servicio está activo, que CRI no está deshabilitado y que la imagen sandbox corresponde al baseline pause:3.10.2. Si el servicio falla, consultar journalctl antes de continuar.

### 7. Herramienta de diagnóstico CRI

Descargar crictl v1.36.0 y verificar la integridad del archivo:

```bash
D=$(mktemp -d)
curl -fL --retry 3 https://github.com/kubernetes-sigs/cri-tools/releases/download/v1.36.0/crictl-v1.36.0-linux-amd64.tar.gz -o "$D/crictl-v1.36.0-linux-amd64.tar.gz"
echo "83855e114566a8a8c44c548d515670f51de3a5e1da8b2effb59870e2f10c25a3  $D/crictl-v1.36.0-linux-amd64.tar.gz" | sha256sum -c -
```

Solo si el checksum es correcto:

```bash
sudo tar -xzf "$D/crictl-v1.36.0-linux-amd64.tar.gz" -C /usr/local/bin crictl
sudo tee /etc/crictl.yaml <<'EOF'
runtime-endpoint: unix:///run/containerd/containerd.sock
image-endpoint: unix:///run/containerd/containerd.sock
timeout: 10
debug: false
EOF
sudo crictl version
sudo crictl info | grep -A14 '"conditions"'
```

crictl consulta la interfaz CRI a través del socket Unix, independientemente de la API de Kubernetes. Retirar únicamente el archivo temporal descargado cuando se haya comprobado la instalación.

### 8. Verificación antes de kubeadm

```bash
sudo systemctl enable kubelet
sudo systemctl is-active containerd
sudo crictl version
sudo crictl info | grep -A14 '"conditions"'
sudo containerd config dump | grep -E 'SystemdCgroup|sandbox ='
kubeadm version -o short
crictl --version
apt-mark showhold
```

Esperamos RuntimeReady=true, SystemdCgroup=true, versiones fijadas y ausencia de clúster previo. NetworkReady=false es esperable antes de instalar el CNI. Kubelet puede no permanecer activo hasta recibir su configuración de kubeadm.

En worker2 ya preparado, ejecutar solamente estas comprobaciones y las de transición de [Docker y Compose](Docker-Compose.md); no reinstalar runtime ni reconfigurar servicios a ciegas.

### Alternativa de contingencia (no es el procedimiento de clase)

El archivo [prepare-cka-node.sh](../../scripts/prepare-cka-node.sh) consolida los bloques de preparación. Solo utilizarlo en un nodo limpio y con autorización del instructor; su ejecución íntegra como script no fue ensayada independientemente y no revierte cambios parciales. No ejecutarlo en worker2 después de M00 ni en un nodo con runtime o clúster existente.

## Inicializar solo en el control plane

Verificar IPv4 del nombre con getent ahostsv4 kubernetes-master; corregir /etc/hosts si es necesario, sin entradas contradictorias. Adaptar advertiseAddress a la IP privada real.

```bash
cat > "$HOME/kubeadm-config.yaml" <<'EOF'
apiVersion: kubeadm.k8s.io/v1beta4
kind: InitConfiguration
localAPIEndpoint:
  advertiseAddress: 10.0.0.100
  bindPort: 6443
nodeRegistration:
  name: kubernetes-master
  criSocket: unix:///run/containerd/containerd.sock
---
apiVersion: kubeadm.k8s.io/v1beta4
kind: ClusterConfiguration
kubernetesVersion: v1.36.8
networking:
  podSubnet: 192.168.0.0/16
  serviceSubnet: 10.96.0.0/12
  dnsDomain: cluster.local
---
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
cgroupDriver: systemd
EOF
kubeadm config validate --config="$HOME/kubeadm-config.yaml"
sudo kubeadm config images pull --kubernetes-version=v1.36.8 --cri-socket=unix:///run/containerd/containerd.sock
sudo kubeadm init phase preflight --config="$HOME/kubeadm-config.yaml"
sudo kubeadm init --config="$HOME/kubeadm-config.yaml" --skip-token-print
mkdir -p "$HOME/.kube"
sudo cp -i /etc/kubernetes/admin.conf "$HOME/.kube/config"
sudo chown "$(id -u):$(id -g)" "$HOME/.kube/config"
chmod 600 "$HOME/.kube/config"
```

No ignorar errores de preflight. No compartir token ni kubeconfig. Verificar los static Pods y livez/readyz antes del CNI. CoreDNS Pending y nodo NotReady son esperables en esta fase.

```bash
kubectl get pods -A -o wide
kubectl get --raw='/livez?verbose'
kubectl get --raw='/readyz?verbose'
sudo crictl ps -a
```

## Calico

```bash
mkdir -p "$HOME/cka-manifests"
cd "$HOME/cka-manifests"
curl -fL --retry 3 https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/manifests/calico-vxlan.yaml -o calico-vxlan-original.yaml
echo '7ef10527bef51afbaa0f1e2fbc8bd572200de51cd86484172bb2202a678d4e1c  calico-vxlan-original.yaml' | sha256sum -c -
cp calico-vxlan-original.yaml calico-vxlan.yaml
sed -i '/name: CALICO_IPV4POOL_VXLAN/{n;s/"CrossSubnet"/"Always"/;}' calico-vxlan.yaml
grep -A1 -E 'name: CALICO_IPV4POOL_IPIP|name: CALICO_IPV4POOL_VXLAN' calico-vxlan.yaml
diff -u calico-vxlan-original.yaml calico-vxlan.yaml
```

El diff esperado contiene solo CrossSubnet -> Always para IPv4 (diff devuelve 1 por haber diferencias). Aplicar únicamente tras checksum OK y revisión.

```bash
kubectl apply -f calico-vxlan.yaml
kubectl -n kube-system rollout status ds/calico-node --timeout=300s
kubectl get nodes -o wide
kubectl get --raw='/readyz?verbose'
kubectl get ippools.crd.projectcalico.org -o yaml
ip -d link show vxlan.calico
```

El nodo debe estar Ready, IPPool correcto, vxlanMode Always, ipipMode Never. No quitar el taint del control plane. No cambiar iptables a legacy preventivamente. No habilitar eBPF.

## Incorporar workers

Generar el comando en el control plane: `sudo kubeadm token create --ttl 2h --print-join-command`. Ejecutarlo en cada worker, como root, añadiendo `--cri-socket=unix:///run/containerd/containerd.sock`. No publicar el token. Después:

```bash
kubectl wait --for=condition=Ready node/kubernetes-worker1 node/kubernetes-worker2 --timeout=300s
kubectl -n kube-system rollout status ds/calico-node --timeout=300s
kubectl -n kube-system rollout status ds/kube-proxy --timeout=300s
kubectl get nodes -o wide
kubectl get pods -A -o wide
kubectl get --raw='/readyz?verbose'
```

Verificar conectividad Pod a Pod entre workers, DNS, Service ClusterIP y NodePort, y NetworkPolicy. No usar kubeadm reset sin diagnóstico ni vaciar reglas de firewall. En caso de fallo: sudo crictl ps -a, sudo journalctl -u kubelet -n 100 --no-pager, sudo journalctl -u containerd -n 100 --no-pager. No guardar tokens o claves en evidencias.
