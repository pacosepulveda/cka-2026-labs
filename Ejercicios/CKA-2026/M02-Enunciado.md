# P02-A — Instalación manual del clúster

## Objetivo y preparación

Instalar un clúster de Kubernetes 1.36.8 con un control plane y dos workers, utilizando kubeadm, containerd 2.3.6 y Calico 3.33.1.

Utiliza [Instalacion.md](Instalacion.md) como guía técnica detallada. Realiza los bloques manualmente y comprueba el resultado de cada uno. El script de preparación queda reservado para contingencias autorizadas.

Necesitas tres EC2 propias con acceso SSH/sudo, M00 completado en WORKER2 y ausencia de un clúster previo. No repitas la preparación de WORKER2 ya realizada en M00.

## P02-A.1 — Inventario y red

1. En cada nodo, comprueba hostname, IP privada, Ubuntu, CPU, memoria y disco.
2. Identifica y anota los tres roles: MASTER, WORKER1 y WORKER2. Verifica nombres únicos y comunicación por IP privada.
3. Comprueba que las redes VPC, Pods (192.168.0.0/16) y Services (10.96.0.0/12) no se solapan. No cambies Security Groups automáticamente.
4. Comprueba que no hay un clúster anterior. Ante restos de instalaciones previas, consulta al instructor.

## P02-A.2 — Preparar los nodos

1. En MASTER y WORKER1 limpios, ejecuta el preflight de la guía.
2. Deshabilita swap y comprueba su configuración persistente. Carga los módulos del kernel requeridos y configura los sysctl de red según la guía.
3. Instala y configura containerd con SystemdCgroup=true y el sandbox fijado. Comprueba su estado y el socket CRI.
4. En WORKER2 verifica la transición de M00; no repitas el bloque de instalación para nodos limpios.
5. Configura el repositorio Kubernetes fijado, instala kubeadm, kubelet y kubectl en las versiones indicadas y aplica apt-mark hold según la guía.
6. En todos los nodos comprueba swap desactivado, cgroup2fs, forwarding, versiones y CRI RuntimeReady. No confundas NetworkReady=false antes del CNI con un fallo del runtime.

## P02-A.3 — Inicializar el control plane

1. En MASTER crea la configuración kubeadm v1beta4 usando su IP privada real, el socket CRI indicado y las redes Pod y Service del laboratorio.
2. Valida la configuración, descarga las imágenes y ejecuta el preflight descrito en la guía. No ignores errores.
3. Ejecuta kubeadm init con la configuración validada.
4. Configura el kubeconfig de tu usuario siguiendo la guía; protege el fichero con permisos 600. No compartas admin.conf ni tokens.
5. Comprueba kubectl get nodes, los Pods de kube-system y la respuesta de /readyz. Inspecciona los manifiestos de /etc/kubernetes/manifests sin editarlos.
6. Identifica kube-apiserver, etcd, kube-scheduler y kube-controller-manager. Explica por qué el nodo puede estar NotReady y CoreDNS Pending antes de instalar la red.

## P02-A.4 — Instalar Calico

1. En MASTER descarga y verifica el manifiesto fijado en la guía.
2. Aplica exclusivamente la configuración ensayada de VXLAN Always e IPIP Never, con el CIDR de Pods previsto.
3. Comprueba el estado del operador y de los componentes Calico según el procedimiento, así como la configuración efectiva del IPPool.
4. Verifica que el control plane pasa a Ready y que CoreDNS y kube-proxy están operativos.

## P02-A.5 — Incorporar los workers

1. En MASTER genera un comando join temporal mediante kubeadm siguiendo la guía.
2. Conéctate a WORKER1 y ejecuta el comando con el socket CRI explícito. Comprueba el resultado desde MASTER.
3. Repite en WORKER2. No ejecutes init en los workers.
4. Desde MASTER, verifica la incorporación de ambos nodos y la ejecución de los componentes de red correspondientes. No guardes el token de join en entregables ni repositorios.

## Aceptación y cierre

| Evidencia | Resultado esperado |
| --- | --- |
| kubectl get nodes -o wide | Un control plane y dos workers Ready |
| kubectl get pods -A | Componentes del sistema operativos |
| kubectl get --raw=/readyz | API saludable |
| Rollout de kube-system/coredns | Correcto |
| IPPool Calico | VXLAN Always / IPIP Never |

Si un nodo falla, consulta eventos, crictl y journalctl en el nodo afectado. No ejecutes kubeadm reset ni destruyas recursos AWS para resolver un error sin autorización.

Conserva el clúster para los siguientes módulos. La conectividad HTTP multinodo y DNS se comprobarán en P03; Ready por sí solo no demuestra que la red de aplicaciones funcione. El procedimiento principal se basa en el ensayo de referencia, pero debes comprobar cada resultado en tu propio clúster.
