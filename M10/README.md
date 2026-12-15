# M10 — Helm, Kustomize y extensibilidad

[Volver al índice del curso](../README.md)

Empaquetar aplicaciones, personalizar manifiestos y entender la extensión de la API mediante CRD y controlador.

## Antes de empezar

Tres nodos Ready tras M09, API y DNS operativos. Helm 4.3.3 para P10-A; kubectl con Kustomize integrado para P10-B.

**[Abrir el enunciado del laboratorio](../Ejercicios/CKA-2026/M10-Enunciado.md)**

Ejecuta los comandos desde la raíz de la copia local del repositorio, salvo indicación expresa del enunciado. Sigue las instrucciones del instructor antes de aplicar o corregir manifiestos.

## P10-A · Helm

- [modulo10-chart/](../Ejercicios/Modulo10/modulo10-chart/)
- [M10-values-dev.yaml](../Ejercicios/CKA-2026/M10-values-dev.yaml)
- [M10-values-prod.yaml](../Ejercicios/CKA-2026/M10-values-prod.yaml)

## P10-B · Kustomize

**Guías:** [README.md](../Ejercicios/CKA-2026/Kustomize/README.md).

- [base/](../Ejercicios/CKA-2026/Kustomize/base/)
- [dev/](../Ejercicios/CKA-2026/Kustomize/overlays/dev/)
- [prod/](../Ejercicios/CKA-2026/Kustomize/overlays/prod/)
- [staging/](../Ejercicios/CKA-2026/Kustomize/overlays/staging/) (solo renderizado)

## P10-C · CRD y controlador

**Guías:** [README.md](../Ejercicios/CRD/README.md).

- [00-crd.yaml](../Ejercicios/CRD/00-crd.yaml)
- [01-namespace-controller.yaml](../Ejercicios/CRD/01-namespace-controller.yaml)
- [02-rbac.yaml](../Ejercicios/CRD/02-rbac.yaml)
- [03-controller-configmap.yaml](../Ejercicios/CRD/03-controller-configmap.yaml)
- [04-controller-deployment.yaml](../Ejercicios/CRD/04-controller-deployment.yaml)
- [05-namespace-demo.yaml](../Ejercicios/CRD/05-namespace-demo.yaml)
- [06-statefuldaemonset-demo.yaml](../Ejercicios/CRD/06-statefuldaemonset-demo.yaml)

## Ejercicios complementarios

- [Retos de refuerzo y aplicación](complementarios/README.md) (opcionales, después de explicar los conceptos correspondientes).

## Al terminar

Revisa los criterios de aceptación y limpieza del enunciado. Conserva los componentes y los respaldos que deban reutilizarse; elimina solo recursos propios conforme a las instrucciones.

[Volver al índice del curso](../README.md)
