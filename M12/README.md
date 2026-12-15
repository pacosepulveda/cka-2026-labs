# M12 — Ingress y Gateway API

[Volver al índice del curso](../README.md)

Publicar aplicaciones HTTP por hostname y ruta, distribuir tráfico entre versiones y diagnosticar referencias de backend.

## Antes de empezar

Clúster con la línea base 1.36.8, API/DNS operativos y Helm 4.3.3. Solo IP privadas. Conservar los controladores instalados para el resto del curso.

**[Abrir el enunciado del laboratorio](../Ejercicios/CKA-2026/M12-Enunciado.md)**

Ejecuta los comandos desde la raíz de la copia local del repositorio, salvo indicación expresa del enunciado. Sigue las instrucciones del instructor antes de aplicar o corregir manifiestos.

## P12-A · Ingress

- [M12-aquila.yaml](../Ejercicios/CKA-2026/M12-aquila.yaml)
- [M12-ingress.yaml](../Ejercicios/CKA-2026/M12-ingress.yaml)

## P12-B · Gateway API y Aquila

- [02-gateway.yaml](../Ejercicios/Modulo12/GatewayAPI/yaml/02-gateway.yaml)
- [03-httproute-public.yaml](../Ejercicios/Modulo12/GatewayAPI/yaml/03-httproute-public.yaml)
- [04-httproute-backoffice.yaml](../Ejercicios/Modulo12/GatewayAPI/yaml/04-httproute-backoffice.yaml)

Reutiliza las aplicaciones de P12-A. Instala los componentes fijados siguiendo las indicaciones del instructor; no apliques todos los manifiestos del directorio de una vez.

## P12-C · Troubleshooting

- [05-httproute-audit-broken.yaml](../Ejercicios/Modulo12/GatewayAPI/yaml/05-httproute-audit-broken.yaml)
- [06-httproute-audit-fixed.yaml](../Ejercicios/Modulo12/GatewayAPI/yaml/06-httproute-audit-fixed.yaml) (solo tras el diagnóstico)

No abras el manifiesto corregido hasta completar el diagnóstico.

## Ejercicios complementarios

- [Retos de refuerzo y aplicación](complementarios/README.md) (opcionales, después de explicar los conceptos correspondientes y validar los controladores).

## Al terminar

Revisa los criterios de aceptación y limpieza del enunciado. Conserva los componentes y los respaldos que deban reutilizarse; elimina solo recursos propios conforme a las instrucciones.

[Volver al índice del curso](../README.md)
