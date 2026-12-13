# M08 — Scheduling, Jobs y HPA (120 min con teoría)

MASTER, raíz del repositorio. Requisitos: tres nodos Ready, API y DNS sanos, prácticas anteriores limpias. Comprobar ausencia de los namespaces cka-m08-a/b/c y de la etiqueta cka.lab/pool en todos los nodos. Si existe, detenerse; no sobrescribir etiquetas ajenas. No modificar taints ni prioridades del sistema.

## P08-A — Scheduling y admisión (20 min)
1. Crear cka-m08-a y aplicar M08-scheduling.yaml. Diagnosticar Pending del Pod selected mediante eventos y selector.
2. Etiquetar únicamente kubernetes-worker2 con cka.lab/pool=batch; verificar Ready y ubicación. Inspeccionar requests y limits inyectados por LimitRange, QoS y ResourceQuota.
3. Intentar crear un Pod BusyBox con request CPU 400m y limit 400m (memoria request 32Mi y limit 128Mi) mediante manifiesto revisado y dry-run server. Debe ser rechazado por cuota; no persistirlo.
4. Eliminar namespace y etiqueta creada. Confirmar ausencia de ambos antes de P08-B.

## P08-B — Jobs y CronJobs (25 min)
1. Crear cka-m08-b y aplicar M08-batch.yaml. Confirmar Job report-once Pending y observar primer Job de report-cron; Forbid impide solapamientos mientras el anterior está activo.
2. Diagnosticar afinidad obligatoria con eventos FailedScheduling. Corregir únicamente etiqueta cka.lab/pool=batch de worker2.
3. Esperar Complete de report-once, consultar logs, comprobar ubicación. Esperar al menos un Job periódico completado, identificarlo por ownerReference de report-cron, consultar logs y nodo.
4. Suspender CronJob, verificar suspend=true. No confundir suspensión con cancelación de Jobs activos.
5. Eliminar namespace y etiqueta creada; conservar taint del control plane.

## P08-C — Metrics Server y HPA (35 min)
Si Metrics Server ya existe, comprobar versión v0.9.1, APIService y métricas; no reinstalar ni añadir flags duplicados. Si no existe y no hay instalación parcial, descargar en MASTER:
```bash
D=$(mktemp -d)
curl -fL --retry 3 https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.9.1/components.yaml -o "$D/components.yaml"
echo "3c7f57cdbee0f57fb0259a150e8f6d6cb4f29d72d1aa5dce8803151dd6d4c2a1  $D/components.yaml" | sha256sum -c -
```
Solo tras verificar checksum, revisar y aplicar. Si falla por x509 de kubelet sin IP SAN como en P01, el instructor autoriza la excepción docente --kubelet-insecure-tls. Consultar logs antes de aplicar; no usar este bypass en producción.

1. Validar rollout, APIService Available y top nodes (3/3).
2. Crear cka-m08-c y aplicar M08-hpa.yaml. Esperar Deployment Ready y métricas CPU conocidas; verificar requests 50m, límite 200m, objetivo 50%, máximo dos réplicas.
3. Aplicar M08-load.yaml. Observar métricas, eventos SuccessfulRescale y escalado 1→2. Job de carga con límite CPU y duración máxima 180s. Si no escala, revisar logs, métricas y conectividad; no incrementar carga sin autorización.
4. Detener carga eliminando Job si sigue activo. DeadlineExceeded al alcanzar límite es esperado. Observar posible reducción a 1 durante hasta 5 minutos (ventana de estabilización 60s). Registrar resultado observado; no garantizar scale-down.
5. Eliminar namespace propio y verificar ausencia de carga, tres Ready y API sana. Conservar Metrics Server.

**Aceptación:** Pod seleccionado en worker2, cuota rechaza exceso, Job y al menos un Job periódico Complete, métricas disponibles y HPA 1→2. Scale-down se registra por separado. Sin nuevos recursos AWS. P01 validó scale-up, no scale-down; nuevos manifiestos pendientes de ensayo. Imagen hpa-example heredada sin tag explícito; registrar imageID real, no asumir digest fijado.
