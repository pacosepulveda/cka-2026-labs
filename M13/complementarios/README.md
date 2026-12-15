# M13 — Ejercicios complementarios

[Volver al módulo](../README.md)

Trabaja desde MASTER, en el clúster individual autorizado, con tres nodos Ready, API, Calico y DNS sanos. Cada incidencia es independiente. Antes de crear extra-m13-eNN comprueba que no existe; si existe, detente. Crea el namespace y aplica exclusivamente el YAML correspondiente con kubectl -n. El instructor puede preaplicarlo para evitar revelar detalles. No reapliques el manifiesto inicial tras corregirlo. No modifiques componentes del sistema ni permisos globales.

Para cada incidencia registra síntoma, evidencia inicial, causa raíz, cambio mínimo, prueba funcional, prueba negativa cuando proceda, limpieza y estado PASS/FAIL/NOT RUN.

## E01 — Procesamiento interrumpido

Aplica [E01.yaml](E01.yaml) en extra-m13-e01. El Pod processor debe ejecutar un proceso de espera estable, pero no permanece disponible. Diagnostica utilizando estados, eventos, logs y logs anteriores cuando existan. Corrige el problema en una copia del manifiesto y recrea únicamente el Pod afectado.

**Aceptación:** processor Ready, comando de espera estable y ausencia de nuevos reinicios durante la observación.

## E02 — Aplicación desplegada, servicio inaccesible

Aplica [E02.yaml](E02.yaml) en extra-m13-e02. El Deployment orders debe tener una réplica disponible y responder HTTP desde client mediante el nombre del Service. Localiza la causa sin cambiar el Service ni eliminar las comprobaciones de salud.

**Aceptación:** Deployment 1/1 disponible, endpoint Ready, HTTP correcto desde client y prueba de que la comprobación de salud sigue activa.

## E03 — Configuración y datos tras una sustitución

Aplica [E03.yaml](E03.yaml) en extra-m13-e03. reporter debe recibir APP_MODE=training y compartir con su sustituto un archivo /data/marker.txt. Comprueba primero la configuración efectiva, escribe un marcador ficticio y demuestra qué ocurre al sustituir el Pod. Corrige la configuración y el almacenamiento utilizando local-path, solo si el provisioner de P07-C está operativo. Crea un PVC propio de 1Gi RWO. Escribe un nuevo marcador y demuestra que permanece tras otra sustitución sin reescribirlo.

**Aceptación:** APP_MODE correcto, explicación de la pérdida inicial, PVC Bound y persistencia del segundo marcador. No se pretende recuperar el marcador perdido de emptyDir. No elimines PVC enlazados con datos durante el diagnóstico.

## E04 — Dos barreras de conectividad

Aplica [E04.yaml](E04.yaml) en extra-m13-e04. inventory debe responder HTTP por nombre desde client, mientras outsider debe seguir bloqueado. Comprueba DNS, Service, EndpointSlices, puerto del servidor y NetworkPolicy. Corrige únicamente los campos necesarios; no elimines la política ni amplíes los orígenes permitidos.

**Aceptación:** DNS correcto desde ambos clientes, HTTP correcto desde client y fallo HTTP desde outsider con timeout acotado. Registra evidencias de ambas causas y correcciones.

## E05 — Permisos excesivos

Aplica [E05.yaml](E05.yaml) en extra-m13-e05. inspector debe poder exclusivamente get/list Pods dentro de su namespace respecto a los recursos evaluados. Comprueba mediante impersonación autorizada y grupos completos los permisos sobre Pods, Deployments y Secrets. Corrige la concesión excesiva sin eliminar el acceso requerido. No consultes contenidos de Secrets ni generes tokens.

**Aceptación:** get/list Pods permitidos; watch/delete Pods, get/list Secrets, list Deployments y list Pods en kube-system denegados. Confirma la lectura real de Pods con la identidad simulada.

## Limpieza

Elimina únicamente el namespace del reto y las copias locales propias después de registrar evidencias. En E03 elimina el Pod antes del PVC, registra el PV asociado y verifica su desaparición si la clase utiliza Delete. Conserva provisioner y StorageClass. Comprueba tres nodos Ready y readyz.
