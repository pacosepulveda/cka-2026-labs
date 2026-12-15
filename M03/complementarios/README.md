# M03 — Ejercicios complementarios

[Volver al módulo](../README.md)

Realiza únicamente los retos que indique el instructor. Son independientes de P03 y entre sí. Trabaja en tu clúster autorizado, con los tres nodos Ready. No modifiques componentes del sistema, CNI, firewall ni manifiestos estáticos. Utiliza nginx:1.28-alpine cuando se solicite NGINX.

## E01 — Inventario de capacidad

El equipo de operaciones necesita un inventario de los tres nodos sin acceder por SSH. Obtén IP interna, versión de kubelet, sistema operativo, runtime, CPU y memoria (capacidad y asignable). Identifica el rol de cada nodo y explica por qué capacidad y asignable pueden diferir.

**Aceptación:** inventario de los tres nodos con las dos magnitudes diferenciadas. No se crean recursos.

## E02 — Estado y salud del clúster

Un compañero afirma que tener los tres nodos Ready garantiza que el control plane funciona perfectamente. Obtén evidencias de las condiciones de los nodos, de la salud y disponibilidad del API Server y del estado de los Pods de sistema. Identifica qué comprobaciones no demuestran por sí mismas la salud de todo el clúster.

**Aceptación:** evidencias de los tres niveles y explicación de sus límites. No se crean recursos.

## E03 — Del Pod al runtime

Crea el namespace extra-m03-e03 y un Pod runtime-test con NGINX. Identifica su UID, IP, nodo y container ID desde Kubernetes. Accede por SSH al nodo correspondiente y localiza el sandbox, contenedor e imagen mediante crictl. Relaciona los identificadores de ambas capas. No detengas ni elimines contenedores desde el runtime.

**Aceptación:** Pod Ready y correspondencia demostrada entre API, sandbox y contenedor.

**Limpieza:** elimina exclusivamente el namespace extra-m03-e03.

## E04 — Red del Pod frente a red del nodo

En el namespace extra-m03-e04 crea dos Pods NGINX, uno en cada worker, utilizando colocación explícita. Desde cada Pod inspecciona interfaces y tabla de rutas. Compara su IP con la del nodo y con el Pod CIDR asignado al nodo si existe. Explica cuál es la puerta de enlace observada y por qué no debe suponerse que coincide con la IP del nodo. No modifiques rutas.

**Aceptación:** dos Pods Ready en workers distintos y evidencias de las interfaces y rutas de ambos; distinguir IP de Pod, IP del nodo y direccionamiento CNI.

**Limpieza:** elimina exclusivamente el namespace extra-m03-e04.

## E05 — DNS: distinguir nombre inexistente de fallo del servidor

En extra-m03-e05 crea un Pod NGINX. Examina su resolv.conf. Consulta el nombre kubernetes.default.svc.cluster.local y después un nombre deliberadamente inexistente bajo el mismo dominio, por ejemplo no-existe-extra-m03-e05.default.svc.cluster.local (comprueba primero que no existe ese Service). Identifica el servidor consultado y compara las respuestas. Si nslookup no está disponible, utiliza un Pod de diagnóstico con busybox:1.36.1 en el mismo namespace.

**Aceptación:** resolución válida del primer nombre, respuesta negativa del segundo y explicación de la diferencia entre NXDOMAIN y timeout. No modifiques CoreDNS.

**Limpieza:** elimina exclusivamente el namespace extra-m03-e05.
