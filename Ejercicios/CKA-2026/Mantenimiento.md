# Mantenimiento — upgrade y recuperación de etcd
Ensayo del 12-12-2026: PASS en tres EC2 de laboratorio; no ejecutar en producción. Ver evidencias del ensayo (documento interno del instructor). Este documento consolida los comandos ensayados; no se ha ejecutado como un único guion. Cada bloque tiene precondiciones. Ejemplos de IP: master 10.0.0.100, workers .101/.102; adaptar a cada alumno. No publicar backups ni credenciales.

## Upgrade

Para realizar la práctica, consulta la [guía paso a paso de P09-B](../../M09/P09-B-Actualizacion.md), con los comandos completos de cada nodo y sus comprobaciones.
1. MASTER: comprobar /readyz, nodos y workloads; crear backup con etcdctl de la imagen activa, inspeccionar con etcdutl, conservar configuración y verificar SHA256. Usar nombres explícitos, no glob en directorios root 0700. Copia protegida fuera de EC2 recomendada.
2. MASTER: cambiar repo APT de v1.36 a v1.37 (guardar copia original), apt-get update, apt-cache madison kubeadm kubelet kubectl; simular instalación y fijar kubeadm=1.37.4-1.1 (unhold, install, hold). Ejecutar sudo kubeadm upgrade plan v1.37.4.
3. Antes de pasar de etcd 3.6.8 a 3.7.0, aplicar transición validada a 3.6.11. Descargar registry.k8s.io/etcd:3.6.11-0 con crictl. Copiar manifiesto original fuera de /etc/kubernetes/manifests; editar una copia, cambiar exclusivamente image a 3.6.11-0, revisar diff y mover copia a manifests/etcd.yaml. Esperar recuperación, verificar versión real con endpoint status, endpoint health, readyz y repetir plan. No reinstalar el clúster por indisponibilidad transitoria.
4. MASTER: nuevo snapshot verificado con 3.6.11. sudo kubeadm config images pull --kubernetes-version=v1.37.4 --cri-socket=unix:///run/containerd/containerd.sock; sudo kubeadm upgrade apply v1.37.4. Comprobar éxito, versión servidor, etcd 3.7.0 y storage version 3.7.0, salud, static Pods.
5. MASTER: kubectl drain kubernetes-master --ignore-daemonsets --timeout=180s; simular e instalar kubelet y kubectl=1.37.4-1.1, conservar hold; systemctl daemon-reload y restart kubelet. Confirmar Ready, versión kubelet real, uncordon y readyz estable.
6. Cada WORKER (uno a la vez): repo v1.37, kubeadm=1.37.4-1.1, sudo kubeadm upgrade node. MASTER: cordon y drain del worker. Guardar previamente manifiestos de Pods sin controller y eliminarlos explícitamente si son desechables. No usar --force general. --delete-emptydir-data solo tras confirmar datos temporales prescindibles. WORKER: actualizar kubelet/kubectl fijados, reiniciar kubelet. MASTER: comprobar versión y Ready, uncordon, recrear Pods de prueba; esperar rollouts antes del siguiente worker.
7. MASTER: verificar 3/3 Ready, /readyz, top nodes, rollouts Calico, kube-proxy, CoreDNS, metrics-server, provisioner y ambos controladores de entrada. Probar ambas rutas por cada IP y NodePort, comprobar contenido. No dejar ambos workers cordonados.

## Snapshot de etcd 3.7.0 y recuperación
Todos los comandos en MASTER; usar exclusivamente entorno desechable y autorizado. La restauración revierte el estado de API a la fecha del snapshot; no recupera datos de volúmenes externos. Conservar directorio previo y backups; no revertir automáticamente tras revision bump. No repetir bloques que ya cambiaron directorios. Verificar hostname y estado antes de cada bloque.

### 1. Marcador y backup
```bash
(
set -euo pipefail
[[ "$(hostname -s)" == kubernetes-master ]]
kubectl create namespace cka-restore-test
kubectl -n cka-restore-test create configmap recovery-marker --from-literal=message=CKA-ETCD-RESTORE-PASS
mkdir -p "$HOME/cka-manifests"
kubectl -n cka-restore-test get cm recovery-marker -o jsonpath='{.metadata.uid}' > "$HOME/cka-manifests/restore-marker.uid"
B=/var/backups/cka/restore-test-137
sudo mkdir -m 700 "$B"
kubectl -n kube-system exec etcd-kubernetes-master -- etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt --key=/etc/kubernetes/pki/etcd/healthcheck-client.key snapshot save /var/lib/etcd/cka-restore-test.db
kubectl -n kube-system exec etcd-kubernetes-master -- etcdutl --write-out=table snapshot status /var/lib/etcd/cka-restore-test.db
sudo mv /var/lib/etcd/cka-restore-test.db "$B/etcd-snapshot.db"
sudo tar -czf "$B/kubernetes-config.tar.gz" -C / etc/kubernetes
sudo chmod 600 "$B/etcd-snapshot.db" "$B/kubernetes-config.tar.gz"
sudo sha256sum "$B/etcd-snapshot.db" "$B/kubernetes-config.tar.gz" | sudo tee "$B/SHA256SUMS"
sudo sha256sum -c "$B/SHA256SUMS"
)
```

### 2. Preparar datos sin parar el clúster
Comprobar nombre y peer URL de etcd.yaml; adaptar las dos referencias de IP siguientes al entorno. Se usa la misma imagen activa, no etcdctl de Ubuntu.
```bash
(
set -euo pipefail
[[ "$(hostname -s)" == kubernetes-master ]]
B=/var/backups/cka/restore-test-137
R=/var/lib/cka-etcd-restore
sudo sha256sum -c "$B/SHA256SUMS"
sudo grep -F -- '--name=kubernetes-master' /etc/kubernetes/manifests/etcd.yaml
sudo grep -F -- '--initial-cluster=kubernetes-master=https://10.0.0.100:2380' /etc/kubernetes/manifests/etcd.yaml
sudo ctr -n k8s.io run --rm registry.k8s.io/etcd:3.7.0-0 cka-etcdutl-version /usr/local/bin/etcdutl version
sudo test ! -e "$R"
sudo mkdir -m 700 "$R"
sudo ctr -n k8s.io run --rm --mount "type=bind,src=$B,dst=/backup,options=rbind:ro" --mount "type=bind,src=$R,dst=/restore,options=rbind:rw" registry.k8s.io/etcd:3.7.0-0 cka-etcd-restore /usr/local/bin/etcdutl snapshot restore /backup/etcd-snapshot.db --data-dir=/restore/data --name=kubernetes-master --initial-cluster=kubernetes-master=https://10.0.0.100:2380 --initial-advertise-peer-urls=https://10.0.0.100:2380 --initial-cluster-token=cka-etcd-recovery --bump-revision=1000000000 --mark-compacted
sudo test -s "$R/data/member/snap/db"
kubectl -n cka-restore-test delete cm recovery-marker
kubectl -n cka-restore-test get cm
)
```

### 3. Detener y cambiar datos
Guardar los manifiestos fuera del directorio observado por kubelet. No detener containerd ni kubelet. Si algún comando falla, detener el procedimiento y revisar el estado.
```bash
(
set -euo pipefail
[[ "$(hostname -s)" == kubernetes-master ]]
H=/etc/kubernetes/cka-restore-hold
M=/etc/kubernetes/manifests
sudo sha256sum -c /var/backups/cka/restore-test-137/SHA256SUMS
sudo test -s /var/lib/cka-etcd-restore/data/member/snap/db
sudo test ! -e /var/lib/etcd-before-restore-137
sudo test ! -e "$H"
[[ "$(sudo stat -c %d /var/lib/etcd)" == "$(sudo stat -c %d /var/lib/cka-etcd-restore/data)" ]]
if sudo mountpoint -q /var/lib/etcd; then exit 1; fi
sudo mkdir -m 700 "$H"
wait_stopped() {
  local name="$1" ids
  for i in $(seq 1 60); do
    ids=$(sudo crictl ps --name "$name" -q) || return 1
    [[ -z "$ids" ]] && return 0
    sleep 2
  done
  return 1
}
for c in kube-scheduler kube-controller-manager kube-apiserver; do sudo mv "$M/$c.yaml" "$H/"; done
for c in kube-scheduler kube-controller-manager kube-apiserver; do wait_stopped "$c"; done
sudo mv "$M/etcd.yaml" "$H/"
wait_stopped etcd
sudo mv -T /var/lib/etcd /var/lib/etcd-before-restore-137
sudo mv -T /var/lib/cka-etcd-restore/data /var/lib/etcd
sudo test -s /var/lib/etcd/member/snap/db
sudo mv "$H/etcd.yaml" "$M/"
)
```
### 4. Recuperar plano de control y validar
```bash
(
set -euo pipefail
[[ "$(hostname -s)" == kubernetes-master ]]
H=/etc/kubernetes/cka-restore-hold
M=/etc/kubernetes/manifests
healthy=false
for i in $(seq 1 60); do
  ID=$(sudo crictl ps --name etcd -q)
  if [[ -n "$ID" ]] && sudo crictl exec "$ID" etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt --key=/etc/kubernetes/pki/etcd/healthcheck-client.key endpoint health; then healthy=true; break; fi
  sleep 3
done
[[ "$healthy" == true ]]
sudo mv "$H/kube-apiserver.yaml" "$M/"
ready=false
for i in $(seq 1 60); do
  if kubectl --request-timeout=5s get --raw=/readyz; then ready=true; break; fi
  sleep 3
done
[[ "$ready" == true ]]
sudo mv "$H/kube-controller-manager.yaml" "$M/"
sudo mv "$H/kube-scheduler.yaml" "$M/"
[[ "$(kubectl -n cka-restore-test get cm recovery-marker -o jsonpath='{.data.message}')" == CKA-ETCD-RESTORE-PASS ]]
[[ "$(kubectl -n cka-restore-test get cm recovery-marker -o jsonpath='{.metadata.uid}')" == "$(cat "$HOME/cka-manifests/restore-marker.uid")" ]]
kubectl wait --for=condition=Ready node --all --timeout=300s
kubectl get --raw=/readyz
kubectl get pods -A
)
```

La recuperación de los complementos puede tardar varios minutos. Comprobar endpoints del Service kubernetes y logs antes de reiniciar; en el ensayo se recuperaron solos. Verificar top nodes, todos los rollouts, HTTP de Ingress/Gateway y crear una nueva HTTPRoute con un hostname distinto para demostrar reconciliación, no solo tráfico preexistente. Conservar backups y directorio previo. Los nombres, UID y NodePorts de cada alumno serán diferentes.

Referencias: https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/ ; https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/ ; https://etcd.io/docs/v3.7/op-guide/recovery/
