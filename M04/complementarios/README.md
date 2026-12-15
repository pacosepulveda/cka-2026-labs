# M04 — Ejercicios complementarios

[Volver al módulo](../README.md)

Realiza los retos después de que el instructor haya explicado y practicado los conceptos correspondientes de P04-A y P04-B. Trabaja desde MASTER, con tu contexto habitual. Cada reto es independiente. Si un namespace indicado ya existe, detente y consulta al instructor. No modifiques recursos del sistema ni cambies el contexto.

## E01 — Descubrir la API

Sin crear recursos, identifica mediante kubectl los nombres de recurso, nombres abreviados (si existen), versiones de API y ámbito (namespaced o global) de Pods, Deployments, Nodes y Namespaces. Comprueba qué recursos de estos pertenecen al grupo apps.

**Aceptación:** tabla con los cuatro recursos y sus características, obtenidas de la API.

## E02 — Diagnóstico a partir de evidencias

Crea el namespace extra-m04-e02 y aplica Ejercicios/CKA-2026/M04-diagnostico.yaml en él. El responsable de operaciones pide un informe que distinga los Pods sanos, el contenedor que reinicia y el que no puede descargar la imagen. Recupera el motivo concreto de cada fallo, las últimas cinco líneas del generador de logs y los logs de la ejecución anterior del contenedor que reinicia. Comprueba la versión de NGINX del Pod sano. No corrijas los fallos.

**Aceptación:** informe con evidencias de estados, eventos, logs y versión; no confundir un problema de registry con un tag inexistente sin evidencia.

**Limpieza:** elimina exclusivamente extra-m04-e02.

## E03 — Selección segura de objetos

Crea extra-m04-e03 y aplica Ejercicios/CKA-2026/M04-aplicacion.yaml en él. Espera a que los dos Deployments estén disponibles. Selecciona solo los Pods frontend, luego los backend, y finalmente ambos grupos con un selector de conjunto. Añade a los Deployments una etiqueta revision=pendiente y al frontend una annotation curso.kubernetes.io/nota con valor revisar. Comprueba si la etiqueta añadida al Deployment aparece en sus Pods.

**Aceptación:** dos frontend, un backend y tres Pods en la selección conjunta; etiqueta y annotation verificadas en los objetos correctos.

**Limpieza:** elimina exclusivamente extra-m04-e03.

## E04 — Validación antes de aplicar

Crea extra-m04-e04. Genera sin persistir un manifiesto de Deployment llamado catalogo con nginx:1.28-alpine mediante dry-run client y salida YAML. Identifica apiVersion, kind y spec. Valida el archivo con dry-run server y demuestra que catalogo aún no existe. Aplica después el manifiesto y comprueba su disponibilidad.

**Aceptación:** manifiesto generado, validación sin persistencia demostrada y Deployment disponible tras aplicar.

**Limpieza:** elimina exclusivamente extra-m04-e04 y el archivo local generado.

## E05 — Identidad y reconciliación

Crea extra-m04-e05 y aplica Ejercicios/CKA-2026/M04-aplicacion.yaml en él. Espera a que ambos Deployments estén disponibles. Identifica el único Pod backend, registra su nombre y UID a partir de su YAML y elimínalo por nombre. Comprueba que se crea otro Pod backend y que el frontend conserva sus dos réplicas. Compara los UID y explica por qué el recurso eliminado no es el que ha vuelto a ejecutarse.

**Aceptación:** backend disponible con UID distinto y frontend con dos Pods Ready.

**Limpieza:** elimina exclusivamente extra-m04-e05.
