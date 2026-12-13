# M10 — Helm, Kustomize y extensibilidad (135 min con teoría)

MASTER, raíz del repositorio. Tres nodos Ready tras M09, API/DNS operativos, ejercicios anteriores limpios. No crear recursos AWS ni usar clúster compartido. Confirmar ausencia de todos los namespaces y recursos globales de práctica antes de crear; no reutilizar ni borrar recursos ajenos.

## P10-A — Helm (35 min)
Verificar Helm 4.3.3. Si falta, descargar binario oficial Linux amd64 y su checksum desde get.helm.sh, ambos de v4.3.3; verificar antes de extraer e instalar. No ejecutar instaladores latest. Usar chart local Ejercicios/Modulo10/modulo10-chart y overlays M10-values-dev.yaml y M10-values-prod.yaml. 
1. Crear cka-m10-a. Inspeccionar Chart.yaml, values, templates y helpers. Renderizar con helm lint y template; verificar nginx:1.28-alpine, ClusterIP, una réplica y título DEV.
2. Instalar release demo; comprobar estado, Deployment Ready, Service y contenido HTTP desde cliente interno.
3. Actualizar con overlay PROD; verificar dos réplicas Ready, revisión 2 y título PROD en todos los Pods. Explicar checksum/html y subPath.
4. Rollback a revisión 1; verificar una réplica, título DEV y nueva revisión Helm. Desinstalar release y eliminar namespace propio.

## P10-B — Kustomize (25 min)
Usar kubectl integrado (Kustomize 5.8.1 en baseline), carpeta Ejercicios/CKA-2026/Kustomize. Renderizar dev, prod y staging; comprobar namespaces, réplicas y annotation de staging. Crear exclusivamente namespaces dev/prod; aplicar ambos overlays, esperar 1/1 y 2/2 Ready. Staging solo render, no desplegar. Explicar diferencias respecto a Helm. Eliminar ambos namespaces.

## P10-C — CRD y controller (35 min)
Solo clúster desechable propio. Revisar Ejercicios/CRD/README.md y manifiestos 00–06. Comprobar ausencia de CRD statefuldaemonsets.lab.formacion.cloud, namespaces sds-lab/sds-lab-system, ClusterRole y ClusterRoleBinding sds-lab-controller. No instalar si existen.
1. Aplicar solo 00-crd.yaml; esperar Established y consultar api-resources y explain.
2. Crear namespace demo y Custom Resource; comprobar que sin controller no aparecen Pods.
3. Aplicar 01–04 en orden; esperar Deployment del controller. Verificar desired/current=2, dos Pods Ready y uno en cada worker.
4. Inspeccionar código de reconciliación, ownerReferences y status; explicar permisos amplios y limitaciones. El controller usa nodeName (no scheduler), polling, emptyDir y no es operador de producción.
5. Guardar UID de Pod de worker1, eliminarlo, esperar mismo nombre y comprobar UID nuevo, Ready y logs. No crear CR arbitrarios ni tocar otros Pods.
6. Eliminar CR, comprobar ausencia de Pods gestionados; eliminar namespaces propios, ClusterRoleBinding, ClusterRole y CRD solo tras confirmar que no quedan otras instancias. Verificar ausencia y API sana.

**Aceptación:** Helm 1→2→1 y HTML DEV→PROD→DEV, Kustomize 1/1 y 2/2, CRD Established y reconciliación real. P01 validó chart genérico, overlays dev/prod y controller original; chart específico modificado, staging y secuencia completa no ensayados. No afirmar PASS hasta ejecutar.
