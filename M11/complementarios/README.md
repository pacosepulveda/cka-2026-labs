# M11 — Ejercicios complementarios

[Volver al módulo](../README.md)

Realiza los retos indicados por el instructor después de explicar los conceptos correspondientes. Trabaja desde MASTER, con tu contexto autorizado, tres nodos Ready, Calico y CoreDNS operativos. Cada reto es independiente. Antes de crear namespaces comprueba que no existen; si existen, detente. Utiliza copias locales de los manifiestos y adapta todas las referencias al namespace, incluido subjects.namespace de los RoleBindings. No modifiques los originales, permisos globales ni políticas del sistema. Usa exclusivamente datos ficticios. En RBAC utiliza impersonación autorizada con los grupos de la ServiceAccount estudiados en P11-A.

## E01 — Dos identidades, permisos diferentes

En extra-m11-e01 adapta M11-rbac.yaml de Ejercicios/CKA-2026, conservando el lector original. Añade una ServiceAccount llamada pod-reader y un Role y RoleBinding propios que le permitan exclusivamente get y list sobre Pods en ese namespace. No habilites tokens automáticos. Comprueba con auth can-i los permisos de ambas identidades para get/list/watch pods, list deployments.apps, delete pods y get secrets en el namespace, y list pods en kube-system. No ejecutes operaciones destructivas.

**Aceptación:** matriz que demuestre las diferencias entre ambas identidades, permisos mínimos de pod-reader y ausencia de acceso a Secrets y kube-system. Si hay concesiones inesperadas, registra e investiga sin alterar permisos ajenos.

## E02 — Identidad y ámbito de una concesión

En extra-m11-e02 y extra-m11-e02-datos crea dos namespaces propios. Crea una ServiceAccount auditor en el primero (sin montaje automático de token). En el segundo, define un Role que permita get y list sobre Pods y un RoleBinding que referencie explícitamente al auditor del primer namespace. Comprueba mediante auth can-i la lectura de Pods en ambos namespaces, la lectura de Deployments y Secrets en el segundo y la eliminación de Pods. Elimina exclusivamente el RoleBinding creado y repite las consultas de lectura.

**Aceptación:** lectura de Pods permitida únicamente en el namespace de datos antes de retirar el binding y denegada en ambos después; explicar la diferencia entre namespace de la identidad y ámbito del RoleBinding. No concedas permisos globales.

## E03 — Aislar únicamente el backend

En extra-m11-e03 adapta M11-netpol-workloads.yaml. Espera los tres workloads y verifica la matriz HTTP inicial (client→frontend, client→backend, frontend→backend). Adapta M11-netpol-default-deny.yaml para seleccionar únicamente role=backend y aislar su Ingress. Repite las conexiones. Aplica una copia adaptada de M11-netpol-allow-frontend-backend.yaml y verifica la recuperación selectiva.

**Aceptación:** inicialmente las tres conexiones funcionan; tras aislar backend solo funciona client→frontend; con la excepción funciona también frontend→backend, pero no client→backend. Utiliza wget con timeout acotado y explica qué Pods selecciona cada política.

## E04 — Permisos de red aditivos

En extra-m11-e04 adapta M11-netpol-workloads.yaml y verifica la matriz inicial. Aplica una copia de M11-netpol-default-deny.yaml y de M11-netpol-allow-client-frontend.yaml, ambas adaptadas al namespace. Crea otra política Ingress independiente para permitir exclusivamente client→backend por el puerto real del servidor (8080/TCP). Comprueba las tres conexiones. Retira únicamente esta última política y repite las pruebas.

**Aceptación:** con ambas excepciones funcionan client→frontend y client→backend, no frontend→backend; al retirar la segunda excepción vuelve a fallar client→backend sin afectar client→frontend. Explica por qué default deny no anula las concesiones adicionales.

## E05 — Aislamiento de salida y resolución DNS

En extra-m11-e05 adapta M11-netpol-workloads.yaml y comprueba HTTP y DNS inicialmente. No apliques políticas Ingress. Adapta M11-netpol-client-egress.yaml al namespace y aplícala. Desde client prueba HTTP directo a las IP de frontend y backend por TCP 8080 y DNS del nombre absoluto kubernetes.default.svc.cluster.local. Adapta M11-netpol-allow-dns-egress-opcional.yaml para seleccionar solo role=client en tu namespace; conserva la selección conjunta de namespace y Pods de CoreDNS y TCP/UDP 53. Aplica y repite las pruebas, incluyendo HTTP por Service frontend y la conexión frontend→backend.

**Aceptación:** salida directa a frontend permitida y a backend bloqueada; DNS inicialmente bloqueado y recuperado con excepción específica; frontend→backend sigue permitido. Si la traducción de Services o DNS no se comporta como se espera, registra resultados y consulta al instructor sin ampliar permisos. Utiliza timeouts acotados.

## Limpieza

Elimina exclusivamente los namespaces creados para el reto y tus copias locales. Comprueba su desaparición y la salud de API, nodos, Calico y CoreDNS. No elimines recursos de otras prácticas.
