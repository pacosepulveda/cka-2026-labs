# M06 — Services y DNS

## Objetivos y preparación

Restaurar el acceso a una aplicación HTTP, investigar selectores y EndpointSlices, resolver nombres entre namespaces y comprobar NodePort.

Desde MASTER, en la raíz del repositorio, comprueba los tres nodos Ready, Calico y CoreDNS operativos, prácticas anteriores limpias y acceso a nginx:1.28-alpine y busybox:1.36. Ejecuta los comandos internos mediante kubectl exec. No crees servicios AWS ni modifiques Security Groups.

Comprueba que svc-troubleshooting y testing-tools no existen. Si existen, revisa su origen antes de continuar.

## Preparación del escenario

1. Aplica [M06-scenario.yaml](M06-scenario.yaml), que crea ambos namespaces, los clientes y la aplicación.
2. Comprueba rollout de catalog-web y Ready de client y external-client.
3. Lista Pods, Services y EndpointSlices en svc-troubleshooting. Anota IP de cada Pod, ClusterIP y puertos de cada Service.
4. Comprueba que wget y nslookup existen en los clientes. No modifiques los manifiestos antes de recopilar evidencias. Los Services contienen errores intencionados.

## P06-A — ClusterIP y endpoints

### A.1. Aislar el problema

1. Identifica las dos réplicas Ready de catalog-web, sus IP y el puerto real de NGINX.
2. Desde client, accede directamente a cada IP de Pod por HTTP y registra el resultado.
3. Desde el mismo cliente, intenta acceder a catalog-web por ClusterIP y por nombre corto. Registra el resultado con una solicitud acotada.
4. Compara las etiquetas de los Pods con spec.selector del Service catalog-web. Consulta los EndpointSlices asociados y anota si contienen direcciones de backend.

### A.2. Reparar el Service

1. Corrige únicamente el selector para seleccionar los dos backends correctos. No cambies el Deployment.
2. Comprueba las dos direcciones en EndpointSlices y repite HTTP. Si sigue fallando, compara el puerto publicado, targetPort, puerto de EndpointSlice y puerto real de NGINX.
3. Corrige únicamente la configuración de destino del Service catalog-web.
4. Comprueba HTTP correcto por ClusterIP y por nombre corto desde client. Explica por qué DNS y la existencia de endpoints no garantizan por sí solos el funcionamiento HTTP.

### A.3. Verificar estabilidad

1. Anota ClusterIP del Service, nombre y UID de uno de los Pods catalog-web.
2. Elimina solo ese Pod. Identifica su reemplazo y verifica UID nuevo, dos réplicas disponibles y actualización de EndpointSlices.
3. Repite HTTP por ClusterIP y comprueba que la dirección del Service no ha cambiado.

## P06-B — DNS entre namespaces

1. Desde client, resuelve catalog-web y el FQDN absoluto catalog-web.svc-troubleshooting.svc.cluster.local. (con punto final). Compara las IP con ClusterIP.
2. Desde external-client en testing-tools, consulta /etc/resolv.conf y anota search y nameserver.
3. Intenta resolver el nombre corto catalog-web. Registra el resultado real; puede verse afectado por dominios externos de búsqueda.
4. Resuelve desde external-client el FQDN absoluto anterior y realiza una solicitud HTTP al FQDN sin punto final.
5. Consulta los Pods de CoreDNS, Service kube-dns y sus EndpointSlices. No modifiques Corefile ni reinicies CoreDNS.
6. Explica por qué los clientes de distintos namespaces pueden necesitar un nombre diferente.

## P06-C — NodePort y targetPort

1. Inspecciona catalog-web-nodeport y registra port, targetPort, nodePort y externalTrafficPolicy. Obtén spec.ports[0].nodePort del objeto; no supongas un puerto fijo.
2. Desde MASTER, consulta las IP privadas de los tres nodos. Intenta HTTP a cada IP y al NodePort asignado usando una solicitud acotada.
3. Compara los EndpointSlices del Service con el puerto real de NGINX. Identifica la configuración incorrecta.
4. Corrige el Service conservando externalTrafficPolicy=Cluster y el NodePort asignado.
5. Repite las tres solicitudes desde MASTER. Si falla solo un nodo, revisa kube-proxy, endpoints y Security Groups con el instructor; no abras reglas automáticamente.
6. Explica qué sucedería con externalTrafficPolicy=Local en un nodo sin endpoint local. No cambies la política para esta práctica. LoadBalancer y ExternalName se tratan conceptualmente.

## Criterios de aceptación

| Prueba | Resultado esperado |
| --- | --- |
| HTTP directo a Pods | Correcto en ambas réplicas |
| ClusterIP y nombre corto desde client | HTTP 200 tras reparar |
| Reemplazo de Pod | Nuevo UID, ClusterIP estable |
| FQDN desde ambos namespaces | Resolución a ClusterIP y HTTP 200 |
| NodePort desde MASTER | HTTP 200 en tres IP privadas |

## Limpieza

Elimina exclusivamente svc-troubleshooting y testing-tools creados en esta práctica. Comprueba que han desaparecido y que los tres nodos, API readyz y CoreDNS están operativos. Conserva tus evidencias. Los resultados son criterios de aceptación, no pruebas ya realizadas en tu clúster.
