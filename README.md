# CKA 2026 — Laboratorios del curso

Material de laboratorio para los alumnos de **Kubernetes Administration & CKA Preparation** (5 jornadas). Este repositorio contiene los enunciados de las prácticas, manifiestos, guías de instalación y mantenimiento, y los scripts de preparación de nodos.

> **Importante:** este repositorio **no** incluye las presentaciones, las soluciones del instructor ni el material del simulacro final (M14), que se distribuirá personalmente cuando comience.

## Objetivo del curso

Preparar la administración práctica de un clúster Kubernetes de tres nodos y la certificación **CKA (Certified Kubernetes Administrator)**: instalación desde cero con `kubeadm`, cargas de trabajo, almacenamiento, red, seguridad, mantenimiento del clúster, empaquetado con Helm y Kustomize, y un taller intensivo de troubleshooting con simulacro final.

## Requisitos previos

- **Tres nodos desechables y autorizados** (1 `master` + 2 `workers`), Ubuntu 22.04.5 LTS amd64, acceso SSH con privilegios `sudo`.
- Clúster individual de laboratorio: **nunca producción** y nunca un nodo con un clúster existente.
- Solo **IP privadas**; sin balanceadores de nube ni recursos adicionales del proveedor.
- Conocimientos básicos de Linux, redes (IP, puertos, DNS) y contenedores.

## Arquitectura del entorno

| Componente | Valor |
|---|---|
| SO | Ubuntu 22.04.5 LTS amd64 (kernel 6.8) |
| Runtime | containerd 2.3.6 (cgroups v2, SystemdCgroup=true) |
| Kubernetes inicial | **1.36.8** (kubeadm/kubelet/kubectl 1.36.8-1.1) |
| Kubernetes tras M09 | **1.37.4** |
| CNI | Calico v3.33.1, backend VXLAN (IPIP Never) |
| Pod CIDR | 192.168.0.0/16 |
| Service CIDR | 10.96.0.0/12 |
| Nodos de ejemplo | master 10.0.0.100 · worker1 10.0.0.101 · worker2 10.0.0.102 (adaptar a tu entorno) |
| Metrics Server | v0.9.1 |
| Local Path Provisioner | v0.0.38 |
| Helm | v4.3.3 |
| Ingress | F5 NGINX Ingress Controller 5.8.0 (chart OCI 2.9.0) |
| Gateway API | NGINX Gateway Fabric 2.9.0 (CRDs standard v2.9.0) |
| Docker CE (solo worker2, M00) | 29.10.2 · Compose plugin 2.40.3 |

> **Kubernetes comienza en 1.36.8 y se actualiza a 1.37.4 durante M09** (mantenimiento del clúster, jornada 4). No adelantes el upgrade: las prácticas de J1–J3 están diseñadas sobre 1.36.8.

## Clonación

```bash
git clone https://github.com/pacosepulveda/cka-2026-labs.git
cd cka-2026-labs
```

Ejecuta los comandos de las prácticas **desde la raíz del repositorio**, tal y como indican los enunciados.

## Organización

```
Ejercicios/CKA-2026/            Enunciados y manifiestos del curso actual (M00–M13)
  ├── Instalacion.md            Guía completa de instalación (Docker, containerd, kubeadm)
  ├── Docker-Compose.md         Guía de Docker y Compose (M00)
  ├── Mantenimiento.md          Guía de backup, upgrade y restauración (M09)
  ├── MXX-Enunciado.md          Enunciado de cada práctica
  └── M13/T03.yaml … T07.yaml   Escenarios del taller de troubleshooting
Ejercicios/CRD/                 Laboratorio de CRD y controlador (M10)
Ejercicios/Modulo10/modulo10-chart/   Chart Helm de la práctica M10
Ejercicios/Modulo12/GatewayAPI/yaml/  Manifiestos Gateway API (M12)
Ejercicios/Modulo3/             Ejercicios de red citados por M03
scripts/                        Scripts de preparación y comprobación de nodos
```

## Orden de impartición por jornadas

| Jornada | Módulos | Práctica |
|---|---|---|
| **J1** | M00 · M01 · M02 · M03 (1ª parte) | Docker y Compose · conceptos · instalación kubeadm · red |
| **J2** | M03 (fin) · M04 · M05 · M08 | Red · workloads · probes/escalado · HPA/scheduling |
| **J3** | M06 · M07 · M11 · M12 | Escenarios de fallo · almacenamiento · NetworkPolicy/RBAC · Ingress y Gateway API |
| **J4** | M09 · M10 · M13 (1ª parte) | Mantenimiento y upgrade 1.36.8 → 1.37.4 · Helm/CRD · troubleshooting (1ª parte) |
| **J5** | M13 (fin) · M14 | Troubleshooting · simulacro CKA (material entregado por el instructor) |

## Enunciados

- M00 — Docker y Docker Compose: [`Ejercicios/CKA-2026/M00-Enunciado.md`](Ejercicios/CKA-2026/M00-Enunciado.md)
- M01 — Introducción a Kubernetes y CKA (módulo teórico, sin práctica de laboratorio)
- M02 — Instalación del clúster con kubeadm: [`Ejercicios/CKA-2026/M02-Enunciado.md`](Ejercicios/CKA-2026/M02-Enunciado.md) · diagnóstico opcional: [`M02B-Enunciado.md`](Ejercicios/CKA-2026/M02B-Enunciado.md)
- M03 — Red: [`Ejercicios/CKA-2026/M03-Enunciado.md`](Ejercicios/CKA-2026/M03-Enunciado.md) · ejercicios: [`Ejercicios/Modulo3/Ejercicios Modulo 3.md`](Ejercicios/Modulo3/Ejercicios%20Modulo%203.md)
- M04 — Workloads: [`Ejercicios/CKA-2026/M04-Enunciado.md`](Ejercicios/CKA-2026/M04-Enunciado.md)
- M05 — Probes, escalado y StatefulSets: [`Ejercicios/CKA-2026/M05-Enunciado.md`](Ejercicios/CKA-2026/M05-Enunciado.md)
- M06 — Escenario guiado: [`Ejercicios/CKA-2026/M06-Enunciado.md`](Ejercicios/CKA-2026/M06-Enunciado.md)
- M07 — Almacenamiento: [`Ejercicios/CKA-2026/M07-Enunciado.md`](Ejercicios/CKA-2026/M07-Enunciado.md)
- M08 — HPA, CronJobs y scheduling: [`Ejercicios/CKA-2026/M08-Enunciado.md`](Ejercicios/CKA-2026/M08-Enunciado.md)
- M09 — Mantenimiento y upgrade: [`Ejercicios/CKA-2026/M09-Enunciado.md`](Ejercicios/CKA-2026/M09-Enunciado.md) · guía: [`Mantenimiento.md`](Ejercicios/CKA-2026/Mantenimiento.md)
- M10 — Helm y CRD: [`Ejercicios/CKA-2026/M10-Enunciado.md`](Ejercicios/CKA-2026/M10-Enunciado.md) · chart: [`Ejercicios/Modulo10/modulo10-chart/`](Ejercicios/Modulo10/modulo10-chart/) · CRD: [`Ejercicios/CRD/`](Ejercicios/CRD/)
- M11 — NetworkPolicy y RBAC: [`Ejercicios/CKA-2026/M11-Enunciado.md`](Ejercicios/CKA-2026/M11-Enunciado.md)
- M12 — Ingress y Gateway API: [`Ejercicios/CKA-2026/M12-Enunciado.md`](Ejercicios/CKA-2026/M12-Enunciado.md)
- M13 — Taller de troubleshooting: [`Ejercicios/CKA-2026/M13-Enunciado.md`](Ejercicios/CKA-2026/M13-Enunciado.md)
- M14 — Simulacro: **material reservado**, entregado por el instructor el día del simulacro.

## Guías transversales

- Instalación completa del entorno (Docker, containerd, Kubernetes): [`Ejercicios/CKA-2026/Instalacion.md`](Ejercicios/CKA-2026/Instalacion.md) · scripts: [`scripts/prepare-cka-node.sh`](scripts/prepare-cka-node.sh) · [`scripts/preflight-node.sh`](scripts/preflight-node.sh)
- Docker y Compose: [`Ejercicios/CKA-2026/Docker-Compose.md`](Ejercicios/CKA-2026/Docker-Compose.md)
- Actualización y mantenimiento del clúster: [`Ejercicios/CKA-2026/Mantenimiento.md`](Ejercicios/CKA-2026/Mantenimiento.md)

## Normas del laboratorio

- Clúster individual y desechable: cada alumno trabaja sobre su propio entorno autorizado.
- No consultar soluciones durante los intentos de troubleshooting; registrar PASS/FAIL/NOT RUN según tus evidencias.
- No publicar backups, tokens ni credenciales. No abrir los grupos de seguridad a Internet.
