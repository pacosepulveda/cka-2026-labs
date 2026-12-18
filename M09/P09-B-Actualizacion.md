# P09-B — Actualización del clúster paso a paso

[Volver a M09](README.md) · [Enunciado](../Ejercicios/CKA-2026/M09-Enunciado.md) · [Guía de mantenimiento](../Ejercicios/CKA-2026/Mantenimiento.md)

## 1. Objetivo y condiciones

Actualizar Kubernetes de 1.36.8 a 1.37.4 con kubeadm, un nodo cada vez, conservando el estado del clúster y comprobando la aplicación testigo de P09-A.

| Nodo | Nombre | IP privada de referencia |
| --- | --- | --- |
| MASTER | kubernetes-master | 10.0.0.100 |
| WORKER1 | kubernetes-worker1 | 10.0.0.101 |
| WORKER2 | kubernetes-worker2 | 10.0.0.102 |

| Componente | Inicial | Intermedio | Final |
| --- | --- | --- | --- |
| Kubernetes | 1.36.8 | 1.36.8 | 1.37.4 |
| etcd | 3.6.8 | 3.6.11 | 3.7.0 |
| Paquetes kubeadm, kubelet y kubectl | 1.36.8-1.1 | — | 1.37.4-1.1 |

**Solo para el clúster individual, autorizado y desechable del curso, bajo supervisión del instructor.** No ejecutar en producción. La transición de etcd es específica de estas versiones del laboratorio.

Ejecuta cada bloque por separado, en el nodo indicado. No pegues la guía completa en una terminal. Si falla un comando o una comprobación, detente y consulta al instructor. No repitas operaciones que ya han modificado el estado. No actualices simultáneamente los dos workers.

## 2. MASTER — Comprobaciones y respaldo inicial

### 2.1. Comprobar el clúster

```bash
hostname
kubectl config current-context
kubectl version
kubectl get nodes -o wide
kubectl get --raw='/readyz?verbose'
kubectl get pods -A -o wide
kubectl get pdb -A
kubectl get deployment witness -n cka-m09
sudo kubeadm certs check-expiration
df -h
sudo du -sh /var/lib/etcd
```

Los tres nodos deben estar Ready en 1.36.8; witness debe tener dos réplicas disponibles. Comprueba también espacio en ambos workers con `df -h`. Si Metrics Server está instalado, ejecuta `kubectl top nodes`.

Desde un Pod de witness, prueba DNS y HTTP:

```bash
kubectl -n cka-m09 exec deployment/witness -- nslookup witness
kubectl -n cka-m09 exec deployment/witness -- wget -qO- -T 5 http://witness/
```

Si la imagen no dispone de estas utilidades, utiliza el cliente BusyBox validado en P09-A.

### 2.2. Verificar el respaldo de P09-A

```bash
sudo ls -lh /var/backups/cka/pre-upgrade-136
sudo sha256sum -c /var/backups/cka/pre-upgrade-136/SHA256SUMS
```

Si P09-A se hizo con otra ruta, usa esa ruta real. Debes tener un snapshot validado con etcdutl, una copia de /etc/kubernetes y checksums correctos. Si aún no tienes el respaldo, utiliza los comandos siguientes (solo para la primera creación; si existe el destino, no lo sobreescribas).

```bash
sudo install -d -m 700 /var/backups/cka
B=/var/backups/cka/pre-upgrade-136
sudo test ! -e "$B" && sudo mkdir -m 700 "$B"
```

Confirma que el directorio se acaba de crear y que etcd está sano:

```bash
kubectl -n kube-system exec etcd-kubernetes-master -- \
  etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt \
  --key=/etc/kubernetes/pki/etcd/healthcheck-client.key endpoint health
```

```bash
kubectl -n kube-system exec etcd-kubernetes-master -- \
  etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt \
  --key=/etc/kubernetes/pki/etcd/healthcheck-client.key \
  snapshot save /var/lib/etcd/cka-pre-upgrade-136.db
```

```bash
kubectl -n kube-system exec etcd-kubernetes-master -- \
  etcdutl --write-out=table snapshot status /var/lib/etcd/cka-pre-upgrade-136.db
```

Solo si se ha generado e inspeccionado correctamente:

```bash
sudo mv /var/lib/etcd/cka-pre-upgrade-136.db "$B/etcd-snapshot.db"
sudo tar -czf "$B/kubernetes-config.tar.gz" -C / etc/kubernetes
sudo chmod 600 "$B/etcd-snapshot.db" "$B/kubernetes-config.tar.gz"
sudo sha256sum "$B/etcd-snapshot.db" "$B/kubernetes-config.tar.gz" \
  | sudo tee "$B/SHA256SUMS"
sudo chmod 600 "$B/SHA256SUMS"
sudo sha256sum -c "$B/SHA256SUMS"
```

No avances sin verificar ambos archivos. Conserva una copia externa protegida si es posible. Los backups contienen información sensible; nunca se suben al repositorio.

## 3. MASTER — Actualizar el plano de control

### 3.1. Cambiar el repositorio APT

```bash
hostname
cat /etc/apt/sources.list.d/kubernetes.list
sudo cp -n /etc/apt/sources.list.d/kubernetes.list \
  /etc/apt/sources.list.d/kubernetes.list.pre-137
sudo sed -i 's|/v1.36/|/v1.37/|g' /etc/apt/sources.list.d/kubernetes.list
cat /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
apt-cache madison kubeadm kubelet kubectl
```

Comprueba que el repositorio apunta a v1.37 y que los tres paquetes tienen disponible la versión 1.37.4-1.1.

### 3.2. Actualizar kubeadm y consultar el plan

```bash
apt-mark showhold
sudo apt-mark unhold kubeadm
sudo apt-get install -s kubeadm=1.37.4-1.1
```

Tras revisar la simulación:

```bash
sudo apt-get install -y kubeadm=1.37.4-1.1
sudo apt-mark hold kubeadm
kubeadm version -o short
kubectl version
sudo kubeadm upgrade plan v1.37.4
```

Todavía no se ha actualizado el API Server. No ejecutes upgrade apply hasta completar la transición de etcd.

### 3.3. Transición intermedia de etcd: 3.6.8 → 3.6.11

```bash
sudo grep 'image:' /etc/kubernetes/manifests/etcd.yaml
sudo crictl pull registry.k8s.io/etcd:3.6.11-0
sudo install -d -m 700 /etc/kubernetes/cka-upgrade-backup
sudo cp -n /etc/kubernetes/manifests/etcd.yaml \
  /etc/kubernetes/cka-upgrade-backup/etcd-original.yaml
sudo cp -n /etc/kubernetes/manifests/etcd.yaml \
  /etc/kubernetes/cka-upgrade-backup/etcd-3611.yaml
sudo nano /etc/kubernetes/cka-upgrade-backup/etcd-3611.yaml
```

En la copia cambia exclusivamente la línea de imagen de `registry.k8s.io/etcd:3.6.8-0` a `registry.k8s.io/etcd:3.6.11-0`.

```bash
sudo diff -u /etc/kubernetes/manifests/etcd.yaml \
  /etc/kubernetes/cka-upgrade-backup/etcd-3611.yaml
```

Debe aparecer únicamente el cambio de imagen (diff devuelve 1 al encontrar diferencias). No guardes copias dentro de /etc/kubernetes/manifests: kubelet podría interpretarlas como static Pods adicionales.

```bash
sudo mv /etc/kubernetes/cka-upgrade-backup/etcd-3611.yaml \
  /etc/kubernetes/manifests/etcd.yaml
sudo crictl ps -a --name etcd
```

Espera a que kubelet recree el static Pod. El API Server puede dejar temporalmente de responder; no reinstales el clúster.

```bash
kubectl get --raw='/readyz?verbose'
kubectl -n kube-system get pods -l component=etcd
kubectl -n kube-system exec etcd-kubernetes-master -- etcd --version
kubectl -n kube-system exec etcd-kubernetes-master -- \
  etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt \
  --key=/etc/kubernetes/pki/etcd/healthcheck-client.key endpoint health
kubectl -n kube-system exec etcd-kubernetes-master -- \
  etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt \
  --key=/etc/kubernetes/pki/etcd/healthcheck-client.key \
  --write-out=table endpoint status
```

No avances hasta que etcd sea 3.6.11, esté saludable y la API responda correctamente.

### 3.4. Crear el respaldo intermedio

```bash
B=/var/backups/cka/pre-upgrade-etcd-3611
sudo test ! -e "$B" && sudo mkdir -m 700 "$B"
```

Solo si se acaba de crear el directorio:

```bash
kubectl -n kube-system exec etcd-kubernetes-master -- \
  etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt \
  --key=/etc/kubernetes/pki/etcd/healthcheck-client.key \
  snapshot save /var/lib/etcd/cka-etcd-3611.db

kubectl -n kube-system exec etcd-kubernetes-master -- \
  etcdutl --write-out=table snapshot status /var/lib/etcd/cka-etcd-3611.db
```

Tras comprobar el snapshot:

```bash
sudo mv /var/lib/etcd/cka-etcd-3611.db "$B/etcd-snapshot.db"
sudo tar -czf "$B/kubernetes-config.tar.gz" -C / etc/kubernetes
sudo chmod 600 "$B/etcd-snapshot.db" "$B/kubernetes-config.tar.gz"
sudo sha256sum "$B/etcd-snapshot.db" "$B/kubernetes-config.tar.gz" \
  | sudo tee "$B/SHA256SUMS"
sudo chmod 600 "$B/SHA256SUMS"
sudo sha256sum -c "$B/SHA256SUMS"
```

### 3.5. Ejecutar el upgrade del plano de control

```bash
sudo kubeadm upgrade plan v1.37.4
sudo kubeadm config images pull --kubernetes-version=v1.37.4 \
  --cri-socket=unix:///run/containerd/containerd.sock
```

Si el plan y la descarga de imágenes son correctos:

```bash
sudo kubeadm upgrade apply v1.37.4
```

Confirma cuando kubeadm lo solicite. Espera al mensaje de éxito. Comprueba:

```bash
kubectl version
kubectl get --raw='/readyz?verbose'
kubectl get nodes
kubectl get pods -n kube-system -o wide
kubectl -n kube-system exec etcd-kubernetes-master -- etcd --version
kubectl -n kube-system exec etcd-kubernetes-master -- \
  etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt \
  --key=/etc/kubernetes/pki/etcd/healthcheck-client.key \
  --write-out=table endpoint status
kubectl -n kube-system exec etcd-kubernetes-master -- \
  etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt \
  --key=/etc/kubernetes/pki/etcd/healthcheck-client.key endpoint health
```

El API Server debe mostrar v1.37.4; etcd y su versión de almacenamiento, 3.7.0. Los nodos aún muestran v1.36.8 porque esa columna corresponde a kubelet, no al API Server.

### 3.6. Cordon y drain de MASTER

```bash
kubectl get pods -A --field-selector spec.nodeName=kubernetes-master -o wide
kubectl get pdb -A
kubectl cordon kubernetes-master
kubectl get nodes
```

Cordon impide nuevas asignaciones ordinarias; no desaloja los Pods existentes.

```bash
kubectl drain kubernetes-master --ignore-daemonsets --timeout=180s
kubectl get nodes
```

Drain también realiza cordon, pero aquí separamos las operaciones para entenderlas. Los static Pods y los DaemonSets no se desalojan de esta forma. Si el drain falla, consulta la sección 7 antes de seguir.

### 3.7. Actualizar kubelet y kubectl de MASTER

```bash
sudo apt-mark unhold kubelet kubectl
sudo apt-get install -s kubelet=1.37.4-1.1 kubectl=1.37.4-1.1
```

Revisa la simulación:

```bash
sudo apt-get install -y kubelet=1.37.4-1.1 kubectl=1.37.4-1.1
sudo apt-mark hold kubelet kubectl
sudo systemctl daemon-reload
sudo systemctl restart kubelet
sudo systemctl status kubelet --no-pager
kubelet --version
kubectl get nodes
```

Cuando MASTER esté Ready, SchedulingDisabled y v1.37.4:

```bash
kubectl uncordon kubernetes-master
kubectl get nodes
kubectl get --raw='/readyz'
kubectl rollout status deployment/witness -n cka-m09 --timeout=120s
kubectl -n cka-m09 exec deployment/witness -- nslookup witness
kubectl -n cka-m09 exec deployment/witness -- wget -qO- -T 5 http://witness/
```

**Puerta de aceptación:** MASTER en v1.37.4, workers en v1.36.8, API saludable y witness disponible. La taint del control plane se conserva; uncordon no la elimina.

## 4. WORKER1 — Actualizar el primer worker

### 4.1. En WORKER1: repositorio y kubeadm

Abre una sesión SSH en WORKER1.

```bash
hostname
cat /etc/apt/sources.list.d/kubernetes.list
sudo cp -n /etc/apt/sources.list.d/kubernetes.list \
  /etc/apt/sources.list.d/kubernetes.list.pre-137
sudo sed -i 's|/v1.36/|/v1.37/|g' /etc/apt/sources.list.d/kubernetes.list
cat /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
apt-cache madison kubeadm kubelet kubectl
```

Comprueba disponibilidad de las versiones fijadas.

```bash
sudo apt-mark unhold kubeadm
sudo apt-get install -s kubeadm=1.37.4-1.1
```

Tras revisar la simulación:

```bash
sudo apt-get install -y kubeadm=1.37.4-1.1
sudo apt-mark hold kubeadm
kubeadm version -o short
sudo kubeadm upgrade node
```

En los workers se ejecuta upgrade node, no upgrade apply. Espera a que termine correctamente.

### 4.2. En MASTER: cordon y drain de WORKER1

```bash
kubectl get pods -A --field-selector spec.nodeName=kubernetes-worker1 -o wide
kubectl get pdb -A
kubectl cordon kubernetes-worker1
kubectl get nodes
kubectl get pods -A --field-selector spec.nodeName=kubernetes-worker1 -o wide
```

```bash
kubectl drain kubernetes-worker1 --ignore-daemonsets --timeout=180s
kubectl get nodes
kubectl get pods -n cka-m09 -o wide
```

Si el drain falla, no avances. Consulta la sección 7.

### 4.3. En WORKER1: actualizar kubelet y kubectl

```bash
hostname
sudo apt-mark unhold kubelet kubectl
sudo apt-get install -s kubelet=1.37.4-1.1 kubectl=1.37.4-1.1
```

Tras revisar la simulación:

```bash
sudo apt-get install -y kubelet=1.37.4-1.1 kubectl=1.37.4-1.1
sudo apt-mark hold kubelet kubectl
sudo systemctl daemon-reload
sudo systemctl restart kubelet
sudo systemctl status kubelet --no-pager
kubelet --version
```

### 4.4. En MASTER: comprobar y uncordon

```bash
kubectl get nodes
```

Cuando WORKER1 esté Ready, SchedulingDisabled y v1.37.4:

```bash
kubectl uncordon kubernetes-worker1
kubectl get nodes
kubectl get --raw='/readyz'
kubectl rollout status deployment/witness -n cka-m09 --timeout=120s
kubectl -n cka-m09 exec deployment/witness -- nslookup witness
kubectl -n cka-m09 exec deployment/witness -- wget -qO- -T 5 http://witness/
```

**Puerta de aceptación:** MASTER y WORKER1 v1.37.4; WORKER2 v1.36.8; tres nodos Ready, ninguno SchedulingDisabled, witness 2/2 disponible. Recrea solo los Pods de prueba prescindibles que hubieras eliminado y necesites conservar.

## 5. WORKER2 — Actualizar el segundo worker

### 5.1. En WORKER2: repositorio y kubeadm

Abre una sesión SSH en WORKER2.

```bash
hostname
cat /etc/apt/sources.list.d/kubernetes.list
sudo cp -n /etc/apt/sources.list.d/kubernetes.list \
  /etc/apt/sources.list.d/kubernetes.list.pre-137
sudo sed -i 's|/v1.36/|/v1.37/|g' /etc/apt/sources.list.d/kubernetes.list
cat /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
apt-cache madison kubeadm kubelet kubectl
```

Comprueba disponibilidad de las versiones fijadas.

```bash
sudo apt-mark unhold kubeadm
sudo apt-get install -s kubeadm=1.37.4-1.1
```

Tras revisar la simulación:

```bash
sudo apt-get install -y kubeadm=1.37.4-1.1
sudo apt-mark hold kubeadm
kubeadm version -o short
sudo kubeadm upgrade node
```

### 5.2. En MASTER: cordon y drain de WORKER2

```bash
kubectl get pods -A --field-selector spec.nodeName=kubernetes-worker2 -o wide
kubectl get pdb -A
kubectl cordon kubernetes-worker2
kubectl get nodes
kubectl get pods -A --field-selector spec.nodeName=kubernetes-worker2 -o wide
```

```bash
kubectl drain kubernetes-worker2 --ignore-daemonsets --timeout=180s
kubectl get nodes
kubectl get pods -n cka-m09 -o wide
```

Si el drain falla, no avances. Consulta la sección 7.

### 5.3. En WORKER2: actualizar kubelet y kubectl

```bash
hostname
sudo apt-mark unhold kubelet kubectl
sudo apt-get install -s kubelet=1.37.4-1.1 kubectl=1.37.4-1.1
```

Tras revisar la simulación:

```bash
sudo apt-get install -y kubelet=1.37.4-1.1 kubectl=1.37.4-1.1
sudo apt-mark hold kubelet kubectl
sudo systemctl daemon-reload
sudo systemctl restart kubelet
sudo systemctl status kubelet --no-pager
kubelet --version
```

### 5.4. En MASTER: comprobar y uncordon

```bash
kubectl get nodes
```

Cuando WORKER2 esté Ready, SchedulingDisabled y v1.37.4:

```bash
kubectl uncordon kubernetes-worker2
kubectl get nodes
kubectl get --raw='/readyz'
kubectl rollout status deployment/witness -n cka-m09 --timeout=120s
kubectl -n cka-m09 exec deployment/witness -- nslookup witness
kubectl -n cka-m09 exec deployment/witness -- wget -qO- -T 5 http://witness/
```

Recrea solo los Pods de prueba necesarios que hubieras eliminado durante el drain. Uncordon no devuelve los Pods desalojados al nodo original; vuelve a habilitar el nodo para nuevas asignaciones.

## 6. MASTER — Validación final

### 6.1. Versiones y estado

```bash
kubectl get nodes -o wide
kubectl version
kubectl get --raw='/readyz?verbose'
kubectl get pods -A -o wide
kubectl get daemonsets -A
kubectl get deployments -A
```

Resultado esperado (columnas principales):

```text
NAME                 STATUS   ROLES           VERSION
kubernetes-master    Ready    control-plane   v1.37.4
kubernetes-worker1   Ready    <none>          v1.37.4
kubernetes-worker2   Ready    <none>          v1.37.4
```

### 6.2. Componentes esenciales

```bash
kubectl rollout status daemonset/kube-proxy -n kube-system --timeout=180s
kubectl rollout status deployment/coredns -n kube-system --timeout=180s
kubectl get daemonsets,deployments -A | grep calico
```

Comprueba el namespace real de Calico y sus componentes. Por ejemplo, si se instaló en kube-system:

```bash
kubectl rollout status daemonset/calico-node -n kube-system --timeout=180s
kubectl rollout status deployment/calico-kube-controllers -n kube-system --timeout=180s
```

Si Metrics Server ya estaba instalado:

```bash
kubectl rollout status deployment/metrics-server -n kube-system --timeout=180s
kubectl top nodes
kubectl top pods -A
```

Comprueba el almacenamiento:

```bash
kubectl get storageclass
kubectl get pv
kubectl get pvc -A
```

Si existe Local Path Provisioner, comprueba su Deployment y los volúmenes del laboratorio. Si ya hay controladores Ingress o Gateway, comprueba sus rollouts y las rutas HTTP existentes según el inventario de P09-A. No instales complementos ausentes ni recrees rutas eliminadas.

### 6.3. Aplicación testigo y evidencias

```bash
kubectl rollout status deployment/witness -n cka-m09 --timeout=120s
kubectl get all -n cka-m09
kubectl get endpointslices -n cka-m09
kubectl -n cka-m09 exec deployment/witness -- nslookup witness
kubectl -n cka-m09 exec deployment/witness -- wget -qO- -T 5 http://witness/
```

Comprueba en cada nodo que los paquetes están fijados:

```bash
hostname
dpkg -l | grep -E 'kubeadm|kubelet|kubectl'
apt-mark showhold
```

Guarda el inventario final en MASTER, fuera del repositorio:

```bash
umask 077
mkdir -p "$HOME/cka-m09-inventory"
{
  date -Is
  kubectl version
  kubectl get nodes -o wide
  kubectl get --raw='/readyz?verbose'
  kubectl get pods -A -o wide
  kubectl get deployments -A
  kubectl get daemonsets -A
  kubectl get pdb -A
  sudo kubeadm certs check-expiration
} > "$HOME/cka-m09-inventory/after-upgrade.txt" 2>&1
```

Si guardaste before-upgrade.txt en P09-A:

```bash
diff -u "$HOME/cka-m09-inventory/before-upgrade.txt" \
  "$HOME/cka-m09-inventory/after-upgrade.txt" | less
```

## 7. Diagnóstico de incidencias

### Drain bloqueado

- Pods sin controlador: identifica el namespace, propietario y finalidad. Conserva el manifiesto original y elimina de forma explícita únicamente los Pods de prueba que hayas confirmado que son prescindibles; no se recrearán automáticamente.
- Si hay volúmenes emptyDir, comprueba que perder sus datos temporales es aceptable. Solo entonces vuelve a ejecutar el drain del nodo correspondiente con la opción `--delete-emptydir-data`.
- Si un PodDisruptionBudget impide el desalojo, revisa su estado y las réplicas disponibles. No lo ignores ni utilices `--force` generalizado.
- No actualices kubelet hasta que el drain haya finalizado correctamente.

### API no disponible temporalmente

Desde MASTER:

```bash
sudo crictl ps -a --name etcd
sudo crictl ps -a --name kube-apiserver
sudo journalctl -u kubelet -n 100 --no-pager
```

Consulta los logs del contenedor correspondiente con `sudo crictl logs ID` (sustituye ID por el identificador real). No ejecutes kubeadm reset ni repitas la sustitución de manifiestos.

### Nodo no está Ready o no cambia de versión

Desde el nodo afectado:

```bash
kubelet --version
sudo systemctl status kubelet --no-pager
sudo journalctl -u kubelet -n 100 --no-pager
```

Desde MASTER:

```bash
kubectl get nodes -o wide
kubectl get events -A --sort-by=.metadata.creationTimestamp
```

Consulta `kubectl describe node NOMBRE` sustituyendo NOMBRE por el nodo real. No hagas uncordon si sigue sin estar Ready ni pases al siguiente worker.

## 8. Criterios de aceptación

- [ ] Snapshot de etcd 3.6.8 y configuración verificados.
- [ ] Transición intermedia a 3.6.11 saludable y segundo respaldo verificado.
- [ ] API Server v1.37.4 y etcd 3.7.0 (incluida la versión de almacenamiento).
- [ ] MASTER, WORKER1 y WORKER2 Ready en v1.37.4, sin SchedulingDisabled.
- [ ] Paquetes kubeadm, kubelet y kubectl en versiones fijadas y hold.
- [ ] API readyz, Calico, CoreDNS, kube-proxy y complementos presentes operativos.
- [ ] Witness 2/2 disponible, DNS y HTTP correctos después de cada nodo.
- [ ] Evidencias registradas y respaldos conservados.

No hagas limpieza de witness ni inicies P09-C hasta superar estas comprobaciones.

## Referencias

- [Mantenimiento.md — procedimiento de referencia ensayado](../Ejercicios/CKA-2026/Mantenimiento.md)
- [Actualización de clústeres con kubeadm](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/)
- [kubectl drain](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_drain/)

Esta guía desarrolla los comandos del procedimiento de referencia del curso. No se ha ejecutado como un único guion: la aceptación depende de los resultados del clúster de cada alumno.
