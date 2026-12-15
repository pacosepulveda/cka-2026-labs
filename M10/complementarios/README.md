# M10 — Ejercicios complementarios

[Volver al módulo](../README.md)

Realiza los retos indicados por el instructor después de explicar los conceptos correspondientes. Trabaja desde MASTER, en la raíz del repositorio, con tres nodos Ready. Comprueba que cada namespace no existe antes de crearlo; si existe, detente. Utiliza copias locales, no modifiques los originales. No crees recursos AWS ni instales CRD o controladores adicionales.

## E01 — Precedencia de valores sin instalar

Con el chart local Ejercicios/Modulo10/modulo10-chart y los archivos M10-values-dev.yaml y M10-values-prod.yaml de Ejercicios/CKA-2026, renderiza una release ficticia llamada extra con ambos archivos de valores, primero DEV y después PROD. Repite invirtiendo el orden. Realiza una tercera renderización con DEV seguido de PROD y una opción --set replicaCount=3. Comprueba réplicas, imagen, tipo de Service y título HTML de cada resultado. Utiliza helm lint y helm template; no instales ninguna release.

**Aceptación:** explicar la precedencia de los valores por defecto, archivos y --set, con evidencias de las tres renderizaciones. No se crean recursos.

## E02 — Dos releases independientes

En extra-m10-e02 instala dos releases del mismo chart local, llamadas alfa y beta, usando respectivamente M10-values-dev.yaml y M10-values-prod.yaml. Inspecciona antes los manifiestos renderizados y verifica que no contienen NodePort. Comprueba el estado de cada release, sus Deployments, Services, selectores y contenido HTTP. Desinstala alfa y demuestra que beta conserva sus dos réplicas disponibles y su HTML.

**Aceptación:** nombres y selectores diferenciados, contenido DEV y PROD correcto, y beta operativa después de eliminar alfa.

**Limpieza:** desinstala beta y elimina exclusivamente extra-m10-e02.

## E03 — Cambiar contenido sin cambiar imagen

En extra-m10-e03 instala la release extra con M10-values-dev.yaml. Registra el checksum/html de la plantilla del Deployment, imagen, revisión y contenido HTTP. Prepara una copia de los valores DEV con un título HTML diferente, manteniendo una réplica y la misma imagen. Renderiza, valida y ejecuta helm upgrade con la copia. Comprueba nuevo checksum, revisión y contenido. Ejecuta rollback a la revisión inicial y verifica la recuperación.

**Aceptación:** imagen y número de réplicas constantes, checksum y HTML modificados tras upgrade y recuperados tras rollback; historial Helm coherente. Explica la relación entre subPath y el cambio de plantilla.

**Limpieza:** desinstala extra, elimina exclusivamente extra-m10-e03 y tus copias locales.

## E04 — Un overlay para validación

Copia la carpeta Ejercicios/CKA-2026/Kustomize a un directorio temporal. Crea un overlay nuevo llamado validacion, reutilizando la base y los ejemplos dev y staging. Debe usar el namespace extra-m10-e04, tres réplicas y la annotation curso: validacion en la plantilla del Pod. Mantén nginx:1.28-alpine. Renderiza el overlay y comprueba los campos antes de crear el namespace y aplicar. Verifica tres Pods disponibles y la annotation en sus plantillas y Pods.

**Aceptación:** base original intacta, overlay renderizado con los tres cambios y Deployment disponible en el namespace correcto.

**Limpieza:** elimina exclusivamente extra-m10-e04 y tu copia temporal.

## E05 — Qué aporta una CRD y qué aporta el controlador

Analiza, sin aplicar, Ejercicios/CRD/00-crd.yaml y 06-statefuldaemonset-demo.yaml, y revisa el apartado de funcionamiento del controlador en Ejercicios/CRD/README.md. Identifica grupo, versión, kind, nombre corto, ámbito, subrecurso status y los campos utilizados para mostrar Desired, Current y Nodes. Relaciona el Custom Resource con la CRD. Explica qué ocurriría si solo estuviera instalada la CRD, quién crearía los Pods, qué nodos pretende cubrir el ejemplo, cómo se recuperaría un Pod eliminado y qué limitación tiene emptyDir para conservar datos. Distingue la API extendida del controlador y de un StatefulSet nativo.

**Aceptación:** respuestas justificadas mediante los manifiestos y el comportamiento explicado en M10. No instales ni elimines recursos de ámbito global.

## Cierre

Comprueba los tres nodos Ready y readyz. No elimines releases, namespaces ni recursos de otras prácticas.
