# M08 — Scheduling, Jobs y HPA

## Objetivos y preparación

Controlar la colocación de Pods, comprobar políticas de recursos, ejecutar cargas por lotes y escalar automáticamente una aplicación utilizando métricas.

MASTER, raíz del repositorio. Comprueba tres nodos Ready, API y DNS sanos, prácticas anteriores limpias y ausencia de cka-m08-a, cka-m08-b, cka-m08-c y de la etiqueta cka.lab/pool en todos los nodos. Si existe una etiqueta o namespace, consulta antes de continuar. No cambies taints ni prioridades del sistema.

## P08-A — Scheduling y admisión

### A.1. Diagnosticar un Pod Pending

1. Crea cka-m08-a y aplica [M08-scheduling.yaml](M08-scheduling.yaml).
2. Inspecciona el Pod selected, sus eventos FailedScheduling y su selector de nodo. Compara con las etiquetas actuales de los tres nodos.
3. Etiqueta exclusivamente kubernetes-worker2 con cka.lab/pool=batch.
4. Comprueba que selected se planifica en WORKER2 y está Ready. Explica por qué el scheduler no podía colocarlo antes.

### A.2. Inspeccionar límites y cuota

1. Consulta LimitRange defaults y ResourceQuota budget. Anota los valores de requests y limits predeterminados y los límites totales del namespace.
2. Consulta el YAML del Pod selected después de la admisión. Compara los recursos efectivos con el manifiesto inicial e identifica su clase QoS.
3. Prepara un manifiesto de un Pod BusyBox adicional en cka-m08-a con estos valores:

| Recurso | Request | Limit |
| --- | --- | --- |
| CPU | 400m | 400m |
| Memoria | 32Mi | 128Mi |

4. Valida el manifiesto con dry-run server. Debe ser rechazado por cuota. Identifica la evidencia que distingue un rechazo de admisión de un fallo de scheduling.
5. Comprueba que no se ha creado el Pod adicional.
6. Elimina cka-m08-a y retira exclusivamente la etiqueta cka.lab/pool creada por ti en WORKER2. Comprueba ausencia de ambos antes de continuar.

## P08-B — Jobs y CronJobs

1. Crea cka-m08-b y aplica [M08-batch.yaml](M08-batch.yaml).
2. Identifica Job report-once, CronJob report-cron y los Pods asociados. Consulta schedule, concurrencyPolicy y afinidad de nodo.
3. Diagnostica el estado Pending del Job mediante eventos FailedScheduling. Observa la creación de un Job periódico; la política Forbid impide solapamientos mientras otro sigue activo.
4. Corrige exclusivamente la etiqueta de WORKER2 a cka.lab/pool=batch.
5. Comprueba que report-once alcanza Complete. Identifica el Pod, nodo, código de salida y logs.
6. Identifica al menos un Job periódico completado por su ownerReference a report-cron. Consulta sus logs y nodo.
7. Suspende el CronJob y comprueba spec.suspend=true. Distingue suspensión de nuevas ejecuciones y cancelación de Jobs activos.
8. Elimina cka-m08-b y retira únicamente la etiqueta creada en WORKER2. Conserva el taint del control plane.

## P08-C — Metrics Server y HPA

### C.1. Preparar las métricas

Si Metrics Server ya existe, comprueba versión v0.9.1, APIService y métricas; no reinstales ni añadas flags duplicados. Si no existe y no hay instalación parcial, descarga en MASTER:

```bash
D=$(mktemp -d)
curl -fL --retry 3 https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.9.1/components.yaml -o "$D/components.yaml"
echo "3c7f57cdbee0f57fb0259a150e8f6d6cb4f29d72d1aa5dce8803151dd6d4c2a1  $D/components.yaml" | sha256sum -c -
```

Solo después de verificar el checksum, revisa y aplica. Si falla por x509 de kubelet sin IP SAN, consulta los logs y al instructor: únicamente con autorización se permite la excepción docente --kubelet-insecure-tls. No utilices este bypass en producción.

1. Comprueba rollout de Metrics Server y APIService v1beta1.metrics.k8s.io Available.
2. Ejecuta kubectl top nodes y comprueba métricas de los tres nodos. No continúes con HPA sin métricas operativas.

### C.2. Desplegar la aplicación y examinar HPA

1. Crea cka-m08-c y aplica [M08-hpa.yaml](M08-hpa.yaml).
2. Identifica Deployment web, Service web y HorizontalPodAutoscaler web. Comprueba una réplica Ready.
3. Consulta el YAML del Deployment y HPA. Registra CPU request 50m, límite 200m, objetivo de utilización 50% y máximo de dos réplicas.
4. Consulta top pods y HPA; comprueba que la métrica de CPU es conocida. Registra imageID real de registry.k8s.io/hpa-example, cuya referencia no fija tag explícito.

### C.3. Generar carga y observar el escalado

1. Aplica [M08-load.yaml](M08-load.yaml). Identifica el Job loadgen y sus límites de recursos y activeDeadlineSeconds.
2. Observa HPA, métricas CPU y réplicas del Deployment web. Registra el cambio de una a dos réplicas y eventos SuccessfulRescale.
3. Comprueba que las dos réplicas están Ready. Si no escala, investiga logs, métricas y conectividad; no incrementes la carga sin autorización.
4. Detén la carga eliminando el Job si sigue activo. DeadlineExceeded al alcanzar su límite es esperado.
5. Observa la posible reducción a una réplica según la política de estabilización configurada. Registra el resultado real; no se garantiza la reducción durante la práctica.
6. Explica cómo se relacionan CPU request, utilización observada y objetivo del HPA.

## Criterios de finalización y limpieza

| Apartado | Evidencia |
| --- | --- |
| A | selected en WORKER2, valores de LimitRange y rechazo por cuota |
| B | Job y al menos un Job periódico Complete, logs y suspensión |
| C | Métricas disponibles, HPA escala 1→2; reducción registrada por separado |

Elimina exclusivamente cka-m08-c y verifica ausencia del Job de carga, tres nodos Ready y API sana. Conserva Metrics Server. Comprueba que no queda la etiqueta de práctica en WORKER2. No declares PASS sin evidencias reales.
