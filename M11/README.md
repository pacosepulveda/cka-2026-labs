# M11 — RBAC y NetworkPolicy

[Volver al índice del curso](../README.md)

Aplicar mínimo privilegio y comprobar flujos de red permitidos y denegados.

## Antes de empezar

Tres nodos Ready, Calico y CoreDNS sanos; autorización para impersonación en la práctica RBAC.

**[Abrir el enunciado del laboratorio](../Ejercicios/CKA-2026/M11-Enunciado.md)**

Ejecuta los comandos desde la raíz de la copia local del repositorio, salvo indicación expresa del enunciado. Sigue las instrucciones del instructor antes de aplicar o corregir manifiestos.

## P11-A · Mínimo privilegio

- [M11-rbac.yaml](../Ejercicios/CKA-2026/M11-rbac.yaml)

## P11-B · NetworkPolicy con Calico

- [M11-netpol-workloads.yaml](../Ejercicios/CKA-2026/M11-netpol-workloads.yaml)
- [M11-netpol-default-deny.yaml](../Ejercicios/CKA-2026/M11-netpol-default-deny.yaml)
- [M11-netpol-allow-client-frontend.yaml](../Ejercicios/CKA-2026/M11-netpol-allow-client-frontend.yaml)
- [M11-netpol-allow-frontend-backend.yaml](../Ejercicios/CKA-2026/M11-netpol-allow-frontend-backend.yaml)
- [M11-netpol-client-egress.yaml](../Ejercicios/CKA-2026/M11-netpol-client-egress.yaml) (opcional)
- [M11-netpol-allow-dns-egress-opcional.yaml](../Ejercicios/CKA-2026/M11-netpol-allow-dns-egress-opcional.yaml) (opcional)

## Ejercicios complementarios

- [Retos de refuerzo y aplicación](complementarios/README.md) (opcionales, después de explicar los conceptos correspondientes).

## Al terminar

Revisa los criterios de aceptación y limpieza del enunciado. Conserva los componentes y los respaldos que deban reutilizarse; elimina solo recursos propios conforme a las instrucciones.

[Volver al índice del curso](../README.md)
