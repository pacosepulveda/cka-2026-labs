# M12 — Ingress y Gateway API (90 min con teoría)

MASTER, raíz del repositorio. Tres nodos Ready 1.36.8, línea base de J3 conforme al calendario de impartición (el upgrade a 1.37.4 se realiza en M09, en J4); Helm 4.3.3, API/DNS operativos. Solo IP privadas, sin nuevos recursos AWS. Comprobar ausencia de aquila y de instalaciones homónimas; si existen, detenerse y revisar con instructor. No ejecutar limpieza masiva del material legado.

## P12-A — Ingress (25 min)
Instalar F5 NGINX Ingress Controller 5.8.0, chart OCI 2.9.0, según solución. Verificar IngressClass nginx, imagen, NodePort dinámico y externalTrafficPolicy Cluster. Crear aquila y aplicar M12-aquila.yaml. Esperar los cinco Deployments Ready. Aplicar M12-ingress.yaml y probar desde MASTER las IP privadas de los tres nodos con Host aquila.local y backoffice.aquila.local, rutas / y /api. Verificar contenido portal, API v1 y backoffice. No usar rewrite específico de ingress-nginx comunitario. Eliminar solo aquila-ingress al finalizar; conservar controlador y aplicaciones.

## P12-B — Gateway API y Aquila (25 min)
Instalar CRD estándar del tag v2.9.0 y NGINX Gateway Fabric 2.9.0 siguiendo solución, comprobando digest y checksum. Verificar GatewayClass Accepted. Aplicar manifiestos originales GatewayAPI/yaml/02-gateway.yaml, 03-httproute-public.yaml y 04-httproute-backoffice.yaml. Verificar Gateway Programmed, rutas Accepted y ResolvedRefs, dataplane Ready y Service NodePort Cluster. Obtener puerto HTTP por jsonpath, no asumir 30080. Probar portal y backoffice en las tres IP privadas. Para /api, realizar 100 peticiones acotadas y contar v1, v2 y errores; no exigir exactamente 90/10. Si solo aparece una versión, investigar pesos, endpoints y muestra. 

## P12-C — Troubleshooting (15 min)
Aplicar 05-httproute-audit-broken.yaml del escenario original. Inspeccionar condiciones de HTTPRoute y Service referenciado, demostrar fallo HTTP y corregir únicamente referencia con 06-httproute-audit-fixed.yaml. Esperar condiciones actuales Accepted/ResolvedRefs y verificar contenido Audit. Eliminar namespace aquila y verificar desaparición de dataplane asociado; conservar controladores y CRDs para M13/M14. No borrar GatewayClasses globalmente ni usar comandos de limpieza del material antiguo.

**Aceptación:** rutas correctas por hostname/path, HTTP positivo en tres IP privadas, ambas versiones canary observadas sin errores, ruta Audit recuperada. P01 validó ambos controladores y 12/12 HTTP básicos; Aquila completo, canary y escenario Audit no ensayados. Si faltan imágenes, chart o capacidad, detener instalación y registrar NOT RUN; no sustituir versiones arbitrariamente.
