# M12 — Ejercicios complementarios

[Volver al módulo](../README.md)

Realiza los retos indicados por el instructor después de explicar los conceptos correspondientes y completar la instalación del controlador necesario. MASTER, raíz del repositorio, tres nodos Ready. Cada reto es independiente y utiliza un namespace propio. Comprueba que no existe antes de crearlo. No reinstales controladores, no cambies clases globales ni Security Groups, no crees LoadBalancers ni utilices IP públicas. Si la versión del clúster o del controlador difiere de la autorizada para P12, consulta al instructor antes de continuar.

## Preparación común

Para cada reto crea extra-m12-eNN (NN es el número del reto). Adapta una copia de Ejercicios/CKA-2026/M12-aquila.yaml sustituyendo el namespace aquila por el del reto. Aplica la copia y espera los cinco Deployments disponibles y sus endpoints Ready. No modifiques los originales. Para pruebas HTTP utiliza curl con Host explícito, IP privada de un nodo y NodePort descubierto en el Service del controlador o dataplane correspondiente, con timeout acotado.

## E01 — Coincidencias exactas y por prefijo

Después de P12-A, en extra-m12-e01 adapta M12-ingress.yaml para usar exclusivamente el hostname e01.aquila.local. Configura / con Prefix hacia portal-service, /api con Prefix hacia api-v1-service y /api con Exact hacia api-v2-service. Conserva ingressClassName nginx y puerto de Service 80. Prueba /, /api, /api/clientes y /aplicacion.

**Aceptación:** identificar el backend de cada respuesta y justificar la precedencia de Exact y Prefix. Si el controlador no admite la combinación, registra el evento y consulta al instructor, sin instalar otro controlador.

## E02 — Diagnosticar el puerto de un backend Ingress

Después de P12-A, en extra-m12-e02 adapta M12-ingress.yaml para publicar únicamente e02.aquila.local con / hacia portal-service y /api hacia api-v1-service. Introduce en la referencia de /api el puerto 8080 en lugar de 80. Inspecciona Ingress, Service, EndpointSlice, eventos y logs del controlador; prueba ambas rutas. Corrige exclusivamente el puerto de la referencia y verifica las dos respuestas.

**Aceptación:** identificar la diferencia entre port y targetPort; demostrar HTTP correcto de ambas rutas tras la corrección. No presupongas un código HTTP concreto durante el fallo.

## E03 — Un Gateway, dos hostnames

Después de P12-B, en extra-m12-e03 adapta 02-gateway.yaml, 03-httproute-public.yaml y 04-httproute-backoffice.yaml de Ejercicios/Modulo12/GatewayAPI/yaml. Usa hostnames e03.aquila.local y backoffice.e03.aquila.local. Simplifica /api para dirigirlo únicamente a api-v1-service. Conserva el listener HTTP y allowedRoutes Same. Identifica el dataplane generado y su NodePort. Prueba / y /api en el host público, y / en backoffice.

**Aceptación:** Gateway Accepted y Programmed, ambas rutas Accepted y ResolvedRefs para su parent y generación actuales, y tres respuestas de los backends previstos.

## E04 — Cambiar el reparto canary

Después de P12-B, en extra-m12-e04 adapta 02-gateway.yaml y 03-httproute-public.yaml al namespace y al hostname e04.aquila.local. Configura pesos 75 y 25 para /api. Verifica condiciones actuales y endpoints. Realiza una muestra de 100 peticiones secuenciales acotadas, contando v1, v2 y errores; detente ante el primer error. Cambia los pesos a 25 y 75, comprueba la nueva generación y repite la muestra.

**Aceptación:** ambas versiones observadas en cada muestra sin errores, cambio de tendencia compatible con los pesos. No se exige una proporción exacta; si difiere, investiga y registra. El texto fijo Peso 90/10 del backend no representa la configuración efectiva.

## E05 — Una referencia a puerto incorrecto en Gateway API

Después de P12-C, en extra-m12-e05 adapta 02-gateway.yaml y 04-httproute-backoffice.yaml al namespace y hostname e05.aquila.local. Verifica primero HTTP correcto. Modifica únicamente backendRefs.port de la ruta para indicar 8080. Observa metadata.generation, condiciones del parent correcto y observedGeneration, Service, EndpointSlice y respuesta HTTP. Corrige el puerto y repite las comprobaciones.

**Aceptación:** identificar la referencia inválida, registrar ResolvedRefs de la generación actual y recuperar Accepted/ResolvedRefs positivos y HTTP correcto. No modificar status ni el Service.

## Limpieza

Elimina únicamente el namespace creado para cada reto y las copias locales propias. Para Gateway API verifica la desaparición del dataplane asociado antes del siguiente reto. Conserva Ingress Controller, NGINX Gateway Fabric, sus releases, clases y CRDs. Comprueba nodos Ready y readyz.
