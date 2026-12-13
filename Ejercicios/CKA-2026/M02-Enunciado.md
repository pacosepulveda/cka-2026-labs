# P02-A — Instalación del clúster (165 min compartidos con teoría y P02-B opcional)

**Objetivo:** tres nodos Ready con Kubernetes 1.36.8, containerd 2.3.6 y Calico 3.33.1. **Prerrequisitos:** tres EC2 propias, SSH/sudo, M00 terminado, sin clúster previo. Usar la guía [Instalacion.md](Instalacion.md) como procedimiento detallado; no repetir la preparación de worker2 ya realizada en M00.

| Fase | Nodo | Evidencia |
|---|---|---|
| Preflight y preparación | Todos | Hostnames únicos, swap off, cgroup2fs, CRI listo |
| Configuración e init | MASTER | API readyz, static Pods |
| Calico | MASTER | IPPool VXLAN Always/IPIP Never, rollout |
| Join | Cada worker | Tres Ready |
| Aceptación | MASTER | API, Calico, kube-proxy y CoreDNS operativos |

1. Comprueba recursos, IP privadas y ausencia de solapamiento VPC/Pod/Service CIDR. No modificar Security Groups automáticamente.
2. En nodos todavía limpios, realiza preflight y la preparación manual por bloques según la guía, comprobando cada resultado. El script de preparación queda reservado para contingencia autorizada. Worker2: comprueba la transición M00, no vuelvas a ejecutar el script que exige nodo limpio.
3. En MASTER crea la configuración kubeadm v1beta4 con IP privada real; valida, descarga imágenes, ejecuta preflight e init. No ignores errores.
4. En MASTER instala kubeconfig con permisos 600; inspecciona static Pods y readyz. CoreDNS Pending y nodo NotReady antes del CNI pueden ser normales.
5. Descarga y verifica Calico según la guía. Aplica exclusivamente el cambio ensayado a VXLAN Always. Comprueba rollout e IPPool.
6. Genera en MASTER comando join temporal; ejecútalo en cada WORKER con socket CRI explícito. No guardar tokens en entregables.
7. En MASTER verifica los tres nodos, todos los rollouts y CoreDNS. Ejecuta P03 para comprobar red funcional; Ready por sí solo no prueba HTTP multinodo.

**Validación:** `kubectl get nodes -o wide`, `kubectl get pods -A`, `kubectl get --raw=/readyz`, `kubectl -n kube-system rollout status deployment/coredns --timeout=300s`. Debe existir un solo control plane y dos workers, todos Ready. Si falla, usa crictl y journalctl en el nodo afectado.

**Limpieza:** conservar el clúster para los siguientes módulos. No ejecutar reset ni destruir recursos AWS.

**Estado:** procedimiento principal basado en P01 PASS; script consolidado y esta secuencia docente completa pendientes de ensayo independiente.
