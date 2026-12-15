# M12 — Ingress y Gateway API

## Objetivos y preparación

Publicar una aplicación HTTP por hostname y ruta, comparar Ingress con Gateway API, distribuir peticiones entre dos versiones de una API y diagnosticar referencias de backend incorrectas.

MASTER, raíz del repositorio. Tres nodos Ready, API/DNS operativos, Helm 4.3.3. La línea base de esta práctica es Kubernetes 1.36.8; si ya realizaste el upgrade de M09, verifica con el instructor la compatibilidad de los controladores fijados en 1.37.4 antes de instalarlos. Solo IP privadas, sin nuevos recursos AWS. Comprueba ausencia de aquila y de instalaciones homónimas; si existen, revisa antes de reutilizarlas. No ejecutes limpieza masiva del material legado.

## P12-A — Ingress

### A.1. Preparar el controlador

1. Instala bajo las indicaciones del instructor F5 NGINX Ingress Controller 5.8.0, chart OCI 2.9.0. No lo sustituyas por ingress-nginx comunitario.
2. Identifica el namespace y Deployment del controlador y comprueba que está Ready.
3. Consulta IngressClass nginx, imagen efectiva y Service NodePort del controlador. Comprueba externalTrafficPolicy=Cluster.
4. Registra el NodePort HTTP realmente asignado; no supongas un puerto fijo.

### A.2. Desplegar Aquila

1. Crea el namespace aquila y aplica [M12-aquila.yaml](M12-aquila.yaml).
2. Comprueba los cinco Deployments disponibles: portal, api-v1, api-v2, backoffice y audit. Inspecciona Services y EndpointSlices.
3. Aplica [M12-ingress.yaml](M12-ingress.yaml). Consulta aquila-ingress y su IngressClass, reglas de host, rutas y backends.
4. Desde MASTER obtén las IP privadas de los tres nodos.

### A.3. Verificar el enrutamiento HTTP

Desde MASTER realiza peticiones HTTP al NodePort del controlador en cada una de las tres IP privadas. Utiliza la cabecera Host indicada; no necesitas crear DNS público ni editar Security Groups.

| Host | Ruta | Backend esperado |
| --- | --- | --- |
| aquila.local | / | portal |
| aquila.local | /api | api-v1 |
| backoffice.aquila.local | / | backoffice |

1. Registra código HTTP y contenido de las nueve peticiones.
2. Compara las reglas del Ingress con los resultados. No utilices anotaciones rewrite específicas de ingress-nginx comunitario.
3. Si falla alguna petición, comprueba controlador, IngressClass, Services, endpoints y puerto asignado.
4. Elimina solo aquila-ingress. Conserva el controlador y los cinco Deployments para P12-B.

## P12-B — Gateway API y Aquila

### B.1. Preparar Gateway API

1. Bajo indicaciones del instructor, instala los CRDs estándar del tag v2.9.0 y NGINX Gateway Fabric 2.9.0, comprobando digest y checksum de los artefactos fijados.
2. Comprueba los tipos disponibles mediante api-resources y el rollout del controlador NGF.
3. Inspecciona GatewayClass nginx y comprueba Accepted. No borres ni sustituyas GatewayClasses compartidas.
4. Explica la diferencia entre IngressClass y GatewayClass.

### B.2. Crear el Gateway y las rutas

Utiliza los manifiestos del directorio Ejercicios/Modulo12/GatewayAPI/yaml. Aplica únicamente los siguientes y en el orden indicado:

1. [02-gateway.yaml](../Modulo12/GatewayAPI/yaml/02-gateway.yaml): Gateway aquila-gateway en aquila.
2. [03-httproute-public.yaml](../Modulo12/GatewayAPI/yaml/03-httproute-public.yaml): ruta pública aquila-public-route.
3. [04-httproute-backoffice.yaml](../Modulo12/GatewayAPI/yaml/04-httproute-backoffice.yaml): ruta aquila-backoffice-route.

Comprueba Gateway Programmed, condiciones Accepted y ResolvedRefs de ambas rutas (de la generación actual), dataplane Ready y Service NodePort con externalTrafficPolicy=Cluster. Obtén el puerto HTTP mediante jsonpath del Service del dataplane, sin asumir 30080. No uses por error el NodePort de Ingress.

### B.3. Validar hosts, rutas y reparto canary

1. Desde MASTER realiza peticiones al NodePort de NGF en las tres IP privadas, con Host aquila.local y ruta /, y Host backoffice.aquila.local y ruta /.
2. Comprueba contenido portal y backoffice respectivamente. Registra HTTP 200 en cada nodo.
3. Inspecciona las reglas de aquila-public-route para /api y sus backendRefs. Identifica las dos versiones y pesos 90/10.
4. Realiza 100 peticiones HTTP acotadas a /api con Host aquila.local. Cuenta respuestas v1, v2 y errores sin ocultar fallos.

| Resultado | Recuento |
| --- | ---: |
| API v1 | |
| API v2 | |
| Errores HTTP/conexión | |
| Total | 100 |

5. Comprueba que aparecen ambas versiones sin errores. No exijas exactamente 90 y 10; explica qué representan los pesos.
6. Si aparece solo una versión, investiga condiciones, endpoints, pesos y tamaño de la muestra.

## P12-C — Troubleshooting de una ruta HTTP

1. Aplica [05-httproute-audit-broken.yaml](../Modulo12/GatewayAPI/yaml/05-httproute-audit-broken.yaml). No consultes el manifiesto corregido todavía.
2. Desde MASTER prueba Host audit.aquila.local y ruta / en el NodePort del Gateway. Registra código HTTP o fallo.
3. Inspecciona aquila-audit-route, sus parentRefs, backendRefs y condiciones Accepted/ResolvedRefs. Contrasta los Services reales de aquila.
4. Identifica la causa raíz y propone la corrección mínima.
5. Tras completar el diagnóstico, aplica [06-httproute-audit-fixed.yaml](../Modulo12/GatewayAPI/yaml/06-httproute-audit-fixed.yaml). Comprueba condiciones actuales Accepted/ResolvedRefs.
6. Repite HTTP a audit.aquila.local en las IP privadas y verifica contenido Audit.

## Criterios de finalización y limpieza

| Apartado | Evidencia |
| --- | --- |
| Ingress | Host/ruta correctos y HTTP en tres IP privadas |
| Gateway API | Gateway Programmed, rutas válidas y dataplane operativo |
| Canary | Ambas versiones de API observadas sin errores |
| Diagnóstico | Ruta Audit recuperada y evidencia de causa raíz |

Elimina exclusivamente el namespace aquila y comprueba la desaparición del dataplane asociado. Conserva ambos controladores y CRDs para los siguientes módulos. No borres GatewayClasses globalmente ni utilices comandos de limpieza del material antiguo.

Si faltan imágenes, chart, compatibilidad o capacidad, detén la instalación y registra NOT RUN; no sustituyas versiones arbitrariamente. Los ensayos de referencia no certifican el escenario Aquila completo.
