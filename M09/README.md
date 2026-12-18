# M09 — Mantenimiento del clúster

[Volver al índice del curso](../README.md)

Inventariar, respaldar, actualizar y recuperar Kubernetes y etcd.

## Antes de empezar

Clúster individual, desechable y autorizado, Kubernetes 1.36.8, tres nodos Ready. Las operaciones de mantenimiento requieren supervisión y respaldos verificados.

**[Abrir el enunciado del laboratorio](../Ejercicios/CKA-2026/M09-Enunciado.md)**

Ejecuta los comandos desde la raíz de la copia local del repositorio, salvo indicación expresa del enunciado. Sigue las instrucciones del instructor antes de aplicar o corregir manifiestos.

## P09-A · Inventario, certificados y respaldo

**Guías:** [Mantenimiento.md](../Ejercicios/CKA-2026/Mantenimiento.md).

- [M09-test.yaml](../Ejercicios/CKA-2026/M09-test.yaml)

## P09-B · Upgrade secuencial a 1.37.4

**[Guía paso a paso: actualización del clúster (P09-B)](P09-B-Actualizacion.md)** — comandos completos para MASTER, WORKER1 y WORKER2, transición de etcd y validación de cada nodo. Consulta también el enunciado.

## P09-C · Restauración de etcd

Consulta el apartado correspondiente del enunciado; no requiere archivos adicionales de este repositorio.

## Ejercicios complementarios

- [Retos de inspección y análisis](complementarios/README.md) (opcionales, después de explicar los conceptos correspondientes; sin cambios en el clúster).

## Al terminar

Revisa los criterios de aceptación y limpieza del enunciado. Conserva los componentes y los respaldos que deban reutilizarse; elimina solo recursos propios conforme a las instrucciones.

[Volver al índice del curso](../README.md)
