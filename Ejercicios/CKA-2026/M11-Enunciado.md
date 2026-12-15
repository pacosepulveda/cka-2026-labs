# M11 — RBAC y NetworkPolicy

## Objetivos y preparación

Aplicar el principio de mínimo privilegio a una identidad de Kubernetes y controlar qué comunicaciones pueden realizar los Pods mediante NetworkPolicy.

Desde MASTER, en la raíz del repositorio, verifica tres nodos Ready, Calico y CoreDNS sanos y prácticas anteriores limpias. Comprueba que rbac-test y netpol-demo no existen. Si existen, revisa su origen antes de continuar. No modifiques RBAC ni políticas del sistema. Usa únicamente datos ficticios.

## P11-A — Mínimo privilegio

### A.1. Identificar los permisos de una aplicación

1. Aplica [M11-rbac.yaml](M11-rbac.yaml). Comprueba el namespace rbac-test y el Deployment nginx Ready.
2. Identifica ServiceAccount rbac-student, Role workload-reader, RoleBinding rbac-student-workload-reader y Secret demo-secret. No imprimas el valor del Secret.
3. Inspecciona las reglas del Role y los subjects y roleRef del RoleBinding. Identifica recursos, verbos y alcance.
4. Explica qué diferencia existe entre la identidad, los permisos y la asociación de ambos.

### A.2. Comprobar la autorización

Como administrador autorizado a impersonar, utiliza kubectl auth can-i con la identidad system:serviceaccount:rbac-test:rbac-student y los tres grupos system:serviceaccounts, system:serviceaccounts:rbac-test y system:authenticated. Especifica el namespace de cada prueba.

Completa la siguiente matriz, registrando lo observado:

| Operación | Namespace | Resultado esperado | Observado |
| --- | --- | --- | --- |
| list pods | rbac-test | yes | |
| list deployments | rbac-test | yes | |
| delete pods | rbac-test | no | |
| get secrets | rbac-test | no | |
| list pods | kube-system | no | |

1. Comprueba una operación real permitida: consulta los Pods de rbac-test mediante kubectl get usando la misma impersonación.
2. Comprueba una operación real denegada: intenta obtener demo-secret mediante la misma identidad. Debe devolver Forbidden. No ejecutes una eliminación real para probar delete.
3. Si algún resultado difiere, investiga Roles, ClusterRoles y bindings asociados a la identidad y sus grupos; no elimines permisos a ciegas.
4. Explica por qué comprobar los permisos como tu usuario administrador no equivale a comprobar los de la ServiceAccount.
5. Elimina exclusivamente rbac-test creado para esta práctica.

## P11-B — NetworkPolicy con Calico

### B.1. Establecer una línea base de conectividad

1. Aplica [M11-netpol-workloads.yaml](M11-netpol-workloads.yaml) y comprueba client, frontend y backend Ready en netpol-demo.
2. Identifica las etiquetas role de los Pods, los Services frontend y backend, y sus EndpointSlices. Comprueba que wget está disponible en los contenedores origen.
3. Mediante kubectl exec desde client, realiza HTTP a http://frontend y http://backend. Desde el Pod del Deployment frontend, realiza HTTP a http://backend.
4. Utiliza el puerto del Service (80) para estas solicitudes, no el puerto de backend (8080). Registra código HTTP y contenido frontend OK o backend OK.

### B.2. Aislar el tráfico

1. Aplica [M11-netpol-default-deny.yaml](M11-netpol-default-deny.yaml). Inspecciona podSelector y policyTypes.
2. Repite las tres solicitudes con un timeout acotado. Todas deben fallar. Si hay dudas, comprueba DNS y endpoints por separado; la política bloquea ingress a los Pods seleccionados, no necesariamente la resolución DNS.
3. Aplica [M11-netpol-allow-client-frontend.yaml](M11-netpol-allow-client-frontend.yaml). Repite las tres solicitudes; solo client→frontend debe funcionar.
4. Aplica [M11-netpol-allow-frontend-backend.yaml](M11-netpol-allow-frontend-backend.yaml). Repite las pruebas: client→frontend y frontend→backend deben funcionar; client→backend debe seguir bloqueado.
5. Compara los selectores y los puertos de cada política. Explica por qué se permite el puerto del Pod (8080) y no el puerto del Service en estas políticas. El frontend del escenario no actúa como proxy: la segunda conexión se origina mediante exec.

### B.3. Comprobar revocación

1. Elimina exclusivamente la NetworkPolicy allow-frontend-to-backend.
2. Repite frontend→backend y client→frontend. Comprueba que solo el primer flujo deja de funcionar.
3. Reaplica el manifiesto correspondiente y verifica recuperación.
4. Registra el resultado real de cada fase y compáralo con esta matriz:

| Fase | client→frontend | client→backend | frontend→backend |
| --- | --- | --- | --- |
| Sin políticas | Permitido | Permitido | Permitido |
| Default deny | Bloqueado | Bloqueado | Bloqueado |
| Allow client→frontend | Permitido | Bloqueado | Bloqueado |
| Allow frontend→backend adicional | Permitido | Bloqueado | Permitido |
| Revocación | Permitido | Bloqueado | Bloqueado |
| Reaplicación | Permitido | Bloqueado | Permitido |

### B.4. Ampliación opcional — Egress y DNS

1. Aplica [M11-netpol-client-egress.yaml](M11-netpol-client-egress.yaml). Inspecciona qué Pods selecciona y qué destinos y puertos permite.
2. Desde client, prueba HTTP a la IP directa del Pod frontend en el puerto 8080. Prueba también resolver kubernetes.default.svc.cluster.local. mediante nslookup.
3. Revisa [M11-netpol-allow-dns-egress-opcional.yaml](M11-netpol-allow-dns-egress-opcional.yaml) antes de aplicarlo. Su selector original abarca todos los Pods y también aísla su salida.
4. Para conservar frontend→backend, crea una copia de trabajo que limite el selector a role=client. Conserva los destinos DNS y puertos UDP/TCP 53.
5. Aplica la copia revisada, comprueba resolución DNS y HTTP por Service desde client y vuelve a probar frontend→backend.
6. Si DNS falla por particularidades de NAT o CNI, registra las evidencias y consulta al instructor; no amplíes permisos indiscriminadamente.

## Criterios de finalización y limpieza

Comprueba la matriz RBAC, la operación Forbidden real, los flujos positivos y negativos y la revocación/reaplicación. Registra egress opcional por separado. Elimina exclusivamente netpol-demo creado para esta práctica y verifica que no quedan ambos namespaces, los tres nodos están Ready y la API sigue sana.

No declares PASS sin resultados reales de tu clúster.
