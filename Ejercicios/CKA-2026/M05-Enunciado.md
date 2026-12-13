# M05 — Workloads (120 min con teoría)

**Nodo:** MASTER, desde la raíz de la copia local del repositorio. **Prerrequisitos:** tres nodos Ready, API saludable, P04 limpio, kubeconfig propio, imágenes nginx:1.28-alpine y busybox:1.36 disponibles. No modificar taints, firewall ni componentes de sistema. Antes de crear cada namespace, verificar que no existe; no reutilizar ni eliminar recursos ajenos.

## P05-A — Deployment, rollout y rollback (30 min)
Objetivo: operar una aplicación sin estado y recuperar una revisión fallida. Adaptado de Modulo5/EjerciciosPropuestos/Ejercicio01.

1. Crear cka-m05-a y aplicar M05-deployment.yaml. Esperar rollout y comprobar tres réplicas disponibles, ReplicaSet y Service ClusterIP.
2. Desde un Pod NGINX del Deployment, consultar por HTTP el Service tienda-web. Verificar que wget existe y que el nombre se resuelve; no confundir ausencia de herramienta con fallo de red.
3. Escalar a cinco, esperar disponibilidad y volver a tres. Comparar historial antes y después; explicar por qué no cambia la revisión.
4. Cambiar únicamente la label version de la plantilla del Pod de v1 a v2 mediante patch. Comprobar nuevo ReplicaSet, rollout exitoso y registrar revisión válida. No descargar una segunda versión de NGINX.
5. Introducir nginx:cka-m05-inexistente en el contenedor web. Observar eventos, Pods nuevos y disponibilidad anterior. Usar timeout acotado para rollout status. El fallo es intencional; no esperar indefinidamente.
6. Recuperar la revisión válida mediante rollout undo. Verificar imagen nginx:1.28-alpine, label version=v2, tres réplicas disponibles y HTTP.
7. Eliminar exclusivamente cka-m05-a y comprobar su desaparición.

Opcional, si sobra tiempo: crear otro Deployment con app=tienda-web y version=canary, observar EndpointSlices y distinguir distribución de conexiones de reparto porcentual exacto. No necesita NodePort ni balanceador AWS.

## P05-B — StatefulSet y DaemonSet (20 min)
Objetivo: distinguir identidad estable de cobertura por nodo. Adaptado de Ejercicio02.

1. Crear cka-m05-b y aplicar M05-statefulset.yaml. Esperar tres réplicas; observar contador-0, contador-1, contador-2, Service headless y logs.
2. Guardar UID de contador-1, eliminarlo, esperar recreación y verificar mismo nombre, nuevo UID y reinicio del contador. No hay PVC; identidad no significa persistencia.
3. Escalar a cuatro y después a dos, esperando cada transición. Comprobar ordinales creados/eliminados.
4. Eliminar StatefulSet y su Service para liberar recursos.
5. Aplicar M05-daemonset.yaml y comprobar dos Pods en workers con taint del master intacto. Si hay diferencias, inspeccionar elegibilidad.
6. Opcional: eliminar el DaemonSet inicial y aplicar M05-daemonset-control-plane.yaml; comprobar tres nodos elegibles. No retirar el taint.
7. Eliminar únicamente cka-m05-b y verificar desaparición.

## P05-C — Probes y recuperación (25 min)
Objetivo: distinguir disponibilidad y reinicio. Escenario nuevo.
1. Crear cka-m05-c y aplicar M05-probes.yaml.
2. Observar probe-web: contenedor Running, Ready=false, ruta readiness incorrecta, EndpointSlice sin backend ready. Verificar que startup y liveness válidas no provocan reinicios.
3. Observar probe-live: liveness devuelve error y el contenedor se reinicia. Registrar eventos y restartCount, comparar UID antes/después del reinicio.
4. Reparar las rutas incorrectas en una copia del manifiesto. Como los campos de probes de un Pod existente no se pueden actualizar directamente, eliminar solo ambos Pods de práctica y aplicar el manifiesto corregido.
5. Esperar Ready en ambos, inspeccionar EndpointSlice de probe-web, comprobar HTTP y observar ausencia de nuevos reinicios durante al menos 20 segundos.
6. Eliminar cka-m05-c y verificar readyz y nodos.

**Estado:** enunciado y manifiestos creados y revisados documentalmente. Ninguna de las tres secuencias completas ha sido ensayada en EC2. Resultados esperados, no evidencias. Los escenarios previos de P01 no certifican estas prácticas.
