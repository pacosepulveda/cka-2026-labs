# M05 — Ejercicios complementarios

[Volver al módulo](../README.md)

Realiza únicamente los retos indicados por el instructor después de explicar los conceptos correspondientes. Trabaja desde MASTER, en la raíz del repositorio, con los tres nodos Ready. Antes de crear cada namespace comprueba que no existe; si existe, detente y consulta al instructor. Cada reto es independiente. No modifiques taints, componentes del sistema ni los manifiestos originales del repositorio.

## E01 — Capacidad durante una actualización

Una aplicación web debe mantener sus tres réplicas disponibles durante una actualización ordinaria de su plantilla, permitiendo como máximo una réplica adicional según la estrategia de despliegue. Crea extra-m05-e01. Prepara una copia de M05-deployment.yaml con los parámetros de RollingUpdate adecuados y aplícala. Cambia la etiqueta version de la plantilla a v2 sin cambiar la imagen. Consulta Deployment, ReplicaSets, Pods e historial antes y después.

**Aceptación:** configuración acorde al requisito, rollout completado, tres réplicas disponibles, nuevo ReplicaSet y etiqueta v2. Explica los límites de la estrategia y por qué no garantiza disponibilidad ante cualquier fallo.

**Limpieza:** elimina exclusivamente extra-m05-e01 y tu copia local.

## E02 — Escalado frente a revisión

En extra-m05-e02 aplica M05-deployment.yaml. Registra el historial inicial y los ReplicaSets. Reduce a dos réplicas y después aumenta a cuatro, esperando disponibilidad en cada transición. Cambia entonces la etiqueta version de la plantilla a v3 sin cambiar la imagen. Compara los ReplicaSets y el historial de las tres operaciones.

**Aceptación:** cuatro réplicas disponibles con version=v3; distinguir el escalado de un cambio de plantilla y su efecto en las revisiones.

**Limpieza:** elimina exclusivamente extra-m05-e02.

## E03 — Identidad después de reducir capacidad

En extra-m05-e03 aplica M05-statefulset.yaml. Registra nombres y UID de los tres Pods. Reduce a una réplica, espera que finalice la transición y determina qué ordinal permanece. Recupera las tres réplicas y compara nombres y UID con los iniciales. Explica qué puede afirmarse sobre la identidad y qué no puede afirmarse sobre la persistencia de datos.

**Aceptación:** tres Pods Ready al finalizar, mismo nombre y UID para contador-0 si no hubo incidencias, mismos nombres y nuevos UID para los Pods recuperados.

**Limpieza:** elimina exclusivamente extra-m05-e03.

## E04 — Réplicas frente a cobertura de nodos

En extra-m05-e04 aplica M05-deployment.yaml y M05-daemonset.yaml. Identifica cuántos Pods mantiene cada controlador y en qué nodos se ejecutan. Escala tienda-web a cuatro réplicas y comprueba si cambia la cobertura del DaemonSet. Explica por qué el número de réplicas del Deployment no garantiza una distribución uniforme y por qué el DaemonSet no ocupa el control plane en el entorno habitual.

**Aceptación:** cuatro réplicas web disponibles y un Pod auditor por worker elegible; evidencias de colocación y taints. No modifiques taints ni tolerations.

**Limpieza:** elimina exclusivamente extra-m05-e04.

## E05 — Una aplicación iniciada pero no disponible

En extra-m05-e05 prepara una copia de M05-probes.yaml en la que solo quede el Pod probe-web y su Service. Antes de aplicar, configura una startupProbe y una livenessProbe que consulten la raíz y una readinessProbe que consulte una ruta inexistente distinta de la original. Despliega y comprueba el estado del Pod, eventos, reinicios y EndpointSlice. Corrige exclusivamente la ruta de readiness en la copia y vuelve a crear el Pod según el procedimiento de P05-C. Comprueba disponibilidad y acceso HTTP al Service.

**Aceptación:** distinguir Running de Ready, identificar el fallo de readiness sin atribuirlo a liveness, y demostrar recuperación con un endpoint Ready y HTTP correcto.

**Limpieza:** elimina exclusivamente extra-m05-e05 y tu copia local.
