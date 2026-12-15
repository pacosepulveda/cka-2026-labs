# M10 — Helm, Kustomize y extensibilidad

## Objetivos y preparación

Empaquetar una aplicación con Helm, personalizar recursos mediante Kustomize y comprobar cómo se amplía la API de Kubernetes con un CRD y un controlador.

Trabaja desde MASTER, raíz del repositorio. Comprueba tres nodos Ready tras M09, API/DNS operativos y ejercicios anteriores limpios. Verifica ausencia de los namespaces y recursos globales de práctica antes de crearlos. Solo clúster propio, sin recursos AWS adicionales.

## P10-A — Helm

### A.1. Preparar y renderizar el chart

1. Comprueba Helm 4.3.3. Si no está instalado, descarga el binario oficial Linux amd64 y su checksum de get.helm.sh, ambos de v4.3.3. Verifica integridad antes de extraer e instalar; no uses latest.
2. Localiza el [chart local](../Modulo10/modulo10-chart/), [M10-values-dev.yaml](M10-values-dev.yaml) y [M10-values-prod.yaml](M10-values-prod.yaml).
3. Inspecciona Chart.yaml, values.yaml, templates y helpers. Identifica Deployment, Service y contenido HTML configurado.
4. Ejecuta helm lint sobre el chart con los values DEV. Renderiza la release demo con helm template y el mismo overlay.
5. En el YAML renderizado identifica imagen nginx:1.28-alpine, Service ClusterIP, una réplica y título DEV. Comprueba que no se ha creado una release.

### A.2. Instalar y actualizar

1. Crea cka-m10-a e instala la release demo usando el chart y overlay DEV.
2. Consulta helm list, status y history en ese namespace. Identifica los objetos creados y comprueba el Deployment Ready.
3. Desde un cliente interno autorizado, consulta el Service por HTTP y registra el contenido DEV.
4. Actualiza la misma release utilizando el overlay PROD. Comprueba dos réplicas Ready y revisión 2.
5. Verifica título PROD tanto por Service como directamente en cada Pod. Inspecciona la annotation checksum/html y el montaje subPath. Explica por qué el cambio debe provocar la recreación de los Pods.

### A.3. Recuperar una revisión

1. Consulta helm history y ejecuta rollback a la revisión 1.
2. Comprueba una réplica Ready, contenido DEV y una nueva revisión Helm. Explica por qué rollback no elimina el historial.
3. Desinstala la release demo y verifica su desaparición. Elimina exclusivamente cka-m10-a.

## P10-B — Kustomize

### B.1. Examinar base y overlays

Utiliza kubectl con Kustomize integrado (5.8.1 en el baseline). Consulta [Kustomize/README.md](Kustomize/README.md).

1. Inspecciona Kustomize/base y overlays/dev, overlays/prod y overlays/staging. Localiza los kustomization.yaml y los cambios específicos.
2. Renderiza cada overlay mediante kubectl kustomize, sin aplicarlo.
3. Anota los namespaces declarados, nombres de recursos, réplicas y annotation de staging. Identifica qué campos provienen de base y cuáles cambian por overlay.
4. Comprueba que ninguno de los tres renderizados crea recursos.

### B.2. Desplegar dos entornos

1. Verifica que los namespaces declarados por dev y prod no existen; créalos.
2. Aplica cada overlay mediante kubectl apply -k. No apliques staging.
3. Consulta los Deployments de ambos namespaces; verifica una réplica disponible en dev y dos en prod.
4. Compara los objetos efectivos y explica la diferencia entre parametrizar un chart Helm y transformar manifiestos con Kustomize.
5. Elimina únicamente los namespaces creados para dev/prod; comprueba que staging nunca se desplegó.

## P10-C — CRD y controlador

### C.1. Registrar un tipo de recurso

Consulta [la guía del CRD](../CRD/README.md) y los manifiestos 00–06 del directorio Ejercicios/CRD. Utiliza el orden de este enunciado, no apliques todos los archivos conjuntamente.

1. Comprueba ausencia de CRD statefuldaemonsets.lab.formacion.cloud, namespaces sds-lab y sds-lab-system, ClusterRole y ClusterRoleBinding sds-lab-controller. No instales si ya existen.
2. Aplica únicamente 00-crd.yaml. Comprueba condición Established.
3. Consulta api-resources y explain para StatefulDaemonSet. Identifica grupo, versión, alias sdslab y scope.
4. Aplica 05-namespace-demo.yaml y 06-statefuldaemonset-demo.yaml. Consulta el recurso node-agent en sds-lab y comprueba que sin controlador no aparecen Pods.

### C.2. Dar comportamiento al recurso

1. Aplica 01-namespace-controller.yaml, 02-rbac.yaml, 03-controller-configmap.yaml y 04-controller-deployment.yaml en ese orden.
2. Identifica la ServiceAccount statefuldaemonset-controller, sus permisos, el ConfigMap con el código y el Deployment del controlador en sds-lab-system.
3. Comprueba el rollout del controlador y consulta sus logs.
4. Consulta node-agent y su status desired/current; verifica dos Pods Ready, node-agent-kubernetes-worker1 y node-agent-kubernetes-worker2, uno por worker.
5. Inspecciona ownerReferences, etiquetas y código de reconciliación. Identifica dónde se calcula el estado deseado y dónde se crea o elimina un Pod.
6. Explica las limitaciones: nodeName en vez de scheduler, polling, emptyDir y permisos amplios. Es un controlador docente, no de producción.

### C.3. Comprobar reconciliación y limpiar

1. Registra UID del Pod de WORKER1 y elimínalo exclusivamente.
2. Comprueba que se recrea con el mismo nombre, nuevo UID y Ready. Consulta logs del controlador y del Pod.
3. Elimina el recurso node-agent y verifica que desaparecen los Pods gestionados.
4. Elimina los dos namespaces propios y ClusterRoleBinding/ClusterRole sds-lab-controller.
5. Comprueba que no quedan otras instancias del CRD antes de eliminarlo. Verifica ausencia de todos los recursos de práctica y API sana.

## Criterios de finalización

| Apartado | Evidencia |
| --- | --- |
| A | Helm 1→2→1 réplicas y HTML DEV→PROD→DEV |
| B | Overlays renderizados, dev 1/1 y prod 2/2, staging sin desplegar |
| C | CRD Established, ausencia de Pods sin controlador, reconciliación con UID nuevo |
| Cierre | Recursos exclusivos eliminados y API sana |

Conserva las evidencias reales. Los ensayos de componentes equivalentes no certifican esta secuencia completa.
