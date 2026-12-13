# Instalación base CKA — versión de ensayo diciembre 2026

Esta guía de trabajo reproduce la combinación instalada en tres EC2 de Ubuntu 22.04.5. Validación inicial y red multinodo PASS; reinicio posterior al join y complementos pendientes. Véase evidencias del ensayo (documento interno del instructor). No usar en producción. No ejecutar en un nodo con clúster existente. El script común consolida comandos del ensayo; su ejecución íntegra como script no se ha probado independientemente.

## Topología

Tres instancias t3.medium, 30 GB, IPv4 privadas de ejemplo 10.0.0.100/101/102. Nombres kubernetes-master, kubernetes-worker1, kubernetes-worker2. SSH restringido; Security Groups permiten tráfico entre nodos del mismo alumno (incluidos TCP 6443 y 10250, UDP 4789 y NodePort en prácticas). No abrir API a Internet. Confirmar que no hay solapamiento de CIDR de VPC, Pod 192.168.0.0/16 y Service 10.96.0.0/12.

## Preparación

En cada nodo limpio, ejecutar el script de preparación desde una copia local de la rama del curso, con su nombre de nodo. Revisar primero scripts/preflight-node.sh. Si ya hay Docker o un clúster, no ejecutar a ciegas. El script espera swap desactivada y no elimina datos. No actualizar kernel ni todos los paquetes como parte de esta práctica.

```bash
bash scripts/prepare-cka-node.sh kubernetes-master
# En worker1: bash scripts/prepare-cka-node.sh kubernetes-worker1
# En worker2: bash scripts/prepare-cka-node.sh kubernetes-worker2
```

En worker2, completar primero [Docker y Compose](Docker-Compose.md), detener Docker y reiniciar antes de unirlo al clúster. No instalar Docker en el control plane.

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
