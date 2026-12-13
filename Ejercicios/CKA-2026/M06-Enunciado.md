# M06 — Services y DNS (90 min con teoría)

**Nodo:** MASTER, desde la raíz de la copia local del repositorio. Los comandos dentro de Pods se ejecutan mediante kubectl exec desde MASTER. **Prerrequisitos:** tres nodos Ready, Calico y CoreDNS operativos, prácticas anteriores limpias, acceso a nginx:1.28-alpine y busybox:1.36. No crear servicios AWS ni cambiar Security Groups. Verificar que svc-troubleshooting y testing-tools no existen antes de aplicar el escenario; si existen, detenerse y revisar.

## Preparación
Aplicar M06-scenario.yaml. Esperar rollout de catalog-web y Ready de ambos clientes. Inspeccionar Services, Pods y EndpointSlices. Verificar que los clientes disponen de wget y nslookup. No modificar los manifiestos antes de recopilar evidencias. Los Services contienen errores deliberados.

## P06-A — ClusterIP y endpoints (20 min)
- Identificar las dos réplicas Ready, sus IP y el puerto real del servidor. Probar HTTP directamente a una IP de Pod desde client.
- Probar HTTP por ClusterIP y nombre corto de catalog-web. Registrar el fallo. Comprobar selector, labels y EndpointSlices.
- Corregir únicamente el selector para seleccionar los dos backends; comprobar que aparecen direcciones, pero HTTP sigue fallando.
- Identificar y corregir el segundo problema de configuración del Service. Verificar que HTTP por ClusterIP y nombre corto funciona.
- Guardar ClusterIP y UID de uno de los Pods; eliminar solo ese Pod gestionado y esperar al reemplazo. Comprobar nuevo UID, dos réplicas disponibles, ClusterIP sin cambios y HTTP correcto.

## P06-B — DNS entre namespaces (15 min)
- Desde client, resolver catalog-web y el FQDN absoluto catalog-web.svc-troubleshooting.svc.cluster.local. Comparar resultado con ClusterIP.
- Desde external-client en testing-tools, inspeccionar /etc/resolv.conf y probar el nombre corto. Si resuelve por algún dominio externo, registrar el resultado: no asumir NXDOMAIN universal.
- Resolver el FQDN absoluto y probar HTTP por FQDN sin punto final.
- Comprobar CoreDNS, Service kube-dns y EndpointSlices. No modificar Corefile ni reiniciar CoreDNS en este ejercicio.
- Explicar por qué la resolución DNS no demuestra que la aplicación sea accesible.

## P06-C — NodePort y targetPort (20 min)
- Inspeccionar catalog-web-nodeport y obtener dinámicamente spec.ports[0].nodePort. No asumir 30081.
- Desde MASTER, consultar las IP privadas de los tres nodos y probar HTTP al NodePort con timeout acotado.
- Correlacionar EndpointSlice, puerto de destino y proceso NGINX. Corregir el Service conservando externalTrafficPolicy=Cluster y el NodePort asignado.
- Repetir HTTP desde MASTER a las tres IP privadas. Si falla solo en algún nodo, verificar kube-proxy, endpoints y Security Groups con el instructor; no abrir puertos ni cambiar reglas automáticamente.
- Explicar qué ocurriría con externalTrafficPolicy=Local si un nodo no tiene endpoint local. No cambiar la política como requisito.
- LoadBalancer y ExternalName se tratan conceptualmente. No aprovisionar balanceadores.

## Criterios de aceptación
| Tarea | Evidencia |
|---|---|
| A | HTTP directo y por Service; dos endpoints Ready en puerto correcto; ClusterIP estable tras recreación |
| B | FQDN devuelve ClusterIP y HTTP 200 desde ambos namespaces |
| C | NodePort asignado conservado y HTTP 200 desde MASTER a tres IP privadas |
| Limpieza | Namespaces propios desaparecidos; tres nodos Ready y CoreDNS operativo |

## Limpieza (MASTER)
Eliminar exclusivamente svc-troubleshooting y testing-tools creados en esta práctica. Comprobar su desaparición, nodos y API readyz. No eliminar servicios de sistema.

**Estado:** escenario adaptado de Modulo6/EjerciciosPropuestos y revisado documentalmente. P01 verificó HTTP directo, ClusterIP, DNS, NodePort y externalTrafficPolicy Cluster en pruebas equivalentes; esta secuencia exacta y sus clientes BusyBox aún no se han ensayado.
