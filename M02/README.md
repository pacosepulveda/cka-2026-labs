# M02 — Instalación del clúster con kubeadm

[Volver al índice del curso](../README.md)

Instalar y verificar un clúster de tres nodos con Kubernetes 1.36.8, containerd y Calico.

## Antes de empezar

Tres nodos propios, limpios y autorizados, acceso SSH y sudo. M00 finalizado y transición de worker2 comprobada.

**[Abrir el enunciado del laboratorio](../Ejercicios/CKA-2026/M02-Enunciado.md)**

Ejecuta los comandos desde la raíz de la copia local del repositorio, salvo indicación expresa del enunciado. Sigue las instrucciones del instructor antes de aplicar o corregir manifiestos.

## P02-A · Instalación

**Procedimiento principal:** [Instalación manual, paso a paso](../Ejercicios/CKA-2026/Instalacion.md#preparación-manual-de-los-nodos). Ejecutar y verificar cada bloque; no usar el script para sustituir la práctica.

- [preflight-node.sh](../scripts/preflight-node.sh)
- [prepare-cka-node.sh](../scripts/prepare-cka-node.sh) (solo contingencia, nodo limpio y autorización del instructor)

## P02-B · Diagnóstico del API Server (opcional)

Consulta el apartado correspondiente del enunciado; no requiere archivos adicionales de este repositorio.

[Enunciado específico P02-B](../Ejercicios/CKA-2026/M02B-Enunciado.md). Realizar únicamente con autorización y supervisión.

## Al terminar

Revisa los criterios de aceptación y limpieza del enunciado. Conserva los componentes y los respaldos que deban reutilizarse; elimina solo recursos propios conforme a las instrucciones.

[Volver al índice del curso](../README.md)
