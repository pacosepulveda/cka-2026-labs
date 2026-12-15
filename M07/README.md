# M07 — Almacenamiento y configuración

[Volver al índice del curso](../README.md)

Gestionar ConfigMaps, Secrets, emptyDir y almacenamiento persistente estático y dinámico.

## Antes de empezar

Tres nodos Ready, API y Calico operativos. MASTER; WORKER1 solo cuando se indique en P07-B.

**[Abrir el enunciado del laboratorio](../Ejercicios/CKA-2026/M07-Enunciado.md)**

Ejecuta los comandos desde la raíz de la copia local del repositorio, salvo indicación expresa del enunciado. Sigue las instrucciones del instructor antes de aplicar o corregir manifiestos.

## P07-A · ConfigMap, Secret y emptyDir

- [M07-config.yaml](../Ejercicios/CKA-2026/M07-config.yaml)
- [M07-emptydir.yaml](../Ejercicios/CKA-2026/M07-emptydir.yaml)

## P07-B · PV local estático y Retain

- [M07-static-volume.yaml](../Ejercicios/CKA-2026/M07-static-volume.yaml)
- [M07-static-claim.yaml](../Ejercicios/CKA-2026/M07-static-claim.yaml)
- [M07-static-pod.yaml](../Ejercicios/CKA-2026/M07-static-pod.yaml)

## P07-C · Aprovisionamiento dinámico

- [M07-dynamic-claim.yaml](../Ejercicios/CKA-2026/M07-dynamic-claim.yaml)
- [M07-dynamic-pod.yaml](../Ejercicios/CKA-2026/M07-dynamic-pod.yaml)

El manifiesto del complemento se descarga desde la URL fijada en el enunciado; verifica su checksum antes de aplicarlo.

## Ejercicios complementarios

- [Retos de refuerzo y aplicación](complementarios/README.md) (opcionales, después de explicar los conceptos correspondientes).

## Al terminar

Revisa los criterios de aceptación y limpieza del enunciado. Conserva los componentes y los respaldos que deban reutilizarse; elimina solo recursos propios conforme a las instrucciones.

[Volver al índice del curso](../README.md)
