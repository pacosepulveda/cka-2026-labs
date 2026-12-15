# M05 — Workloads

## Objetivos y preparación

Administrar aplicaciones mediante Deployments, StatefulSets y DaemonSets, gestionar actualizaciones y comprobar el efecto de las probes sobre la disponibilidad.

Trabaja desde MASTER, en la raíz del repositorio, con tu kubeconfig. Comprueba los tres nodos Ready, API saludable, P04 limpio y acceso a nginx:1.28-alpine y busybox:1.36. Antes de crear cada namespace, verifica que no existe; no reutilices recursos ajenos. No cambies taints, firewall ni componentes del sistema.

## P05-A — Deployment, rollout y rollback

### Escenario

La aplicación web de una tienda necesita aumentar su capacidad y desplegar una nueva revisión. Debes verificar que puedes recuperar el servicio tras una actualización fallida.

### A.1. Desplegar la aplicación

1. Crea cka-m05-a y aplica [M05-deployment.yaml](M05-deployment.yaml) en ese namespace.
2. Comprueba el rollout de tienda-web y verifica tres réplicas disponibles.
3. Identifica el ReplicaSet, los tres Pods y el Service tienda-web. Consulta las etiquetas de los Pods y el selector del Service.
4. Desde un Pod del Deployment, utiliza wget para acceder a http://tienda-web. Comprueba primero que wget existe y que el nombre se resuelve. Registra el resultado HTTP.
5. Consulta el historial de rollout e identifica la revisión actual.

### A.2. Escalar

1. Escala tienda-web a cinco réplicas. Comprueba que se crean dos Pods adicionales y que todos están Ready.
2. Reduce de nuevo a tres réplicas y comprueba el estado del ReplicaSet.
3. Consulta el historial de rollout. ¿Se ha creado una revisión nueva? Explica la diferencia entre modificar replicas y modificar la plantilla del Pod.

### A.3. Actualizar la plantilla

1. Consulta la etiqueta version de la plantilla del Deployment.
2. Mediante patch, modifica únicamente spec.template.metadata.labels.version de v1 a v2. No cambies el selector ni la imagen.
3. Comprueba el rollout, identifica el nuevo ReplicaSet y compara sus réplicas con las del anterior.
4. Verifica tres Pods Ready, todos con version=v2. Registra el número de la revisión válida y comprueba HTTP.

### A.4. Diagnosticar y recuperar una revisión fallida

1. Actualiza la imagen del contenedor web a nginx:cka-m05-inexistente.
2. Consulta el rollout con un timeout acotado y observa los ReplicaSets, Pods, estados, eventos e imágenes. El fallo es intencionado.
3. Comprueba qué réplicas siguen disponibles y explica por qué la aplicación puede continuar respondiendo.
4. Utiliza el historial de rollout y recupera la revisión válida mediante rollout undo.
5. Comprueba imagen nginx:1.28-alpine, etiqueta version=v2, tres réplicas disponibles y HTTP correcto.

Opcional: crea otro Deployment con app=tienda-web y version=canary; observa EndpointSlices y explica por qué el número de endpoints no garantiza un reparto porcentual exacto de peticiones. No crees NodePort ni balanceadores AWS.

Elimina solo cka-m05-a y verifica su desaparición.

## P05-B — StatefulSet y DaemonSet

### B.1. Identidad de un StatefulSet

1. Crea cka-m05-b y aplica [M05-statefulset.yaml](M05-statefulset.yaml).
2. Comprueba tres réplicas disponibles: contador-0, contador-1 y contador-2. Identifica su Service headless contador y consulta los logs de cada Pod.
3. Anota el nombre, UID y resultado del contador de contador-1.
4. Elimina exclusivamente contador-1. Comprueba el nuevo Pod con el mismo nombre, nuevo UID y contador reiniciado.
5. Explica por qué la identidad estable no implica que los datos sean persistentes: este escenario no tiene PVC.
6. Escala el StatefulSet a cuatro réplicas; identifica el ordinal nuevo. Reduce a dos y comprueba qué ordinales desaparecen.
7. Elimina el StatefulSet contador y su Service headless para liberar recursos.

### B.2. Cobertura por nodo

1. Aplica [M05-daemonset.yaml](M05-daemonset.yaml) en cka-m05-b.
2. Consulta el DaemonSet auditor-nodo y lista sus Pods con -o wide. Debe haber un Pod en cada worker.
3. Compara desired, current y ready. Examina el taint del control plane y explica su efecto sin modificarlo.
4. Opcional: elimina el DaemonSet anterior y aplica [M05-daemonset-control-plane.yaml](M05-daemonset-control-plane.yaml). Compara las tolerations y verifica tres nodos elegibles. No retires el taint.
5. Elimina cka-m05-b y verifica su desaparición.

## P05-C — Probes y recuperación

### C.1. Observar los fallos

1. Crea cka-m05-c y aplica [M05-probes.yaml](M05-probes.yaml).
2. Inspecciona probe-web: contenedor Running, Ready=false, eventos de readiness y EndpointSlice del Service probe-web. Determina qué ruta HTTP se está comprobando.
3. Comprueba las probes startup y liveness de probe-web, y observa si aumenta restartCount.
4. Inspecciona probe-live: identifica el fallo de liveness, los eventos y los reinicios. Anota el UID del Pod antes y después de un reinicio.
5. Completa una tabla con las tres clases de probe, su finalidad y qué efecto tiene su fallo sobre disponibilidad y reinicios.

### C.2. Reparar y verificar

1. Copia el manifiesto a un fichero de trabajo. Corrige exclusivamente las rutas HTTP erróneas para comprobar la página válida de NGINX.
2. Los campos de probes de un Pod existente no se pueden actualizar directamente. Elimina solo probe-web y probe-live y aplica la copia corregida en cka-m05-c.
3. Comprueba ambos Pods Ready, EndpointSlice de probe-web con backend ready y HTTP correcto mediante el Service.
4. Comprueba que no aparecen nuevos fallos de probes ni aumenta restartCount en las observaciones posteriores.
5. Elimina cka-m05-c; comprueba API readyz y tres nodos Ready.

## Criterios de finalización

| Apartado | Evidencia |
| --- | --- |
| A | 3→5→3 réplicas, nueva revisión v2, error de imagen y recuperación HTTP |
| B | Identidad estable con UID nuevo, ordinales y cobertura del DaemonSet |
| C | Diferencia entre Running y Ready, reinicio por liveness y reparación |
| Cierre | Namespaces propios eliminados y clúster sano |

Los manifiestos se han revisado documentalmente. Registra los resultados de tu propia ejecución.
