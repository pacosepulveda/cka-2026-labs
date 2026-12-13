# Kubernetes Administration & CKA Preparation — Laboratorios

Repositorio de prácticas de administración de Kubernetes. Contiene los enunciados, guías, scripts y manifiestos que necesitas para trabajar en tu clúster de laboratorio.

## Empezar

Clona el repositorio en el entorno indicado por el instructor:

```bash
git clone https://github.com/pacosepulveda/cka-2026-labs.git
cd cka-2026-labs
```

Si ya tienes una copia, comprueba que no tienes cambios locales pendientes antes de actualizarla con `git pull --ff-only`.

**Abre el módulo que indique el instructor en el índice siguiente.** Dentro encontrarás su enunciado y enlaces a los recursos de cada práctica. Ejecuta los comandos desde la raíz de la copia local (`cka-2026-labs/`), salvo indicación expresa del enunciado.

## Módulos

El índice está ordenado por identificador para facilitar la búsqueda, no establece un calendario ni una secuencia obligatoria de impartición.

| Módulo | Contenido |
|---|---|
| [M00 — Docker y Docker Compose](M00/) | Trabajar con imágenes, contenedores, redes, volúmenes y Compose; preparar worker2 para Kubernetes. |
| [M01 — Introducción a Kubernetes y CKA](M01/) | Comprender el modelo declarativo, el papel de Kubernetes y los fundamentos de la certificación. |
| [M02 — Instalación del clúster con kubeadm](M02/) | Instalar y verificar un clúster de tres nodos con Kubernetes 1.36.8, containerd y Calico. |
| [M03 — Arquitectura y networking](M03/) | Identificar los componentes del clúster y comprobar conectividad entre Pods, Calico y DNS interno. |
| [M04 — API y kubectl](M04/) | Operar recursos de la API, investigar estados de contenedores y trabajar con namespaces, selectores y reconciliación. |
| [M05 — Workloads](M05/) | Gestionar Deployments, StatefulSets y DaemonSets; practicar escalado, rollout, rollback y probes. |
| [M06 — Services y DNS](M06/) | Diagnosticar acceso HTTP, selectores, EndpointSlices, DNS entre namespaces y NodePort. |
| [M07 — Almacenamiento y configuración](M07/) | Gestionar ConfigMaps, Secrets, emptyDir y almacenamiento persistente estático y dinámico. |
| [M08 — Scheduling, Jobs y HPA](M08/) | Controlar la planificación de Pods, ejecutar cargas por lotes y utilizar métricas para escalar aplicaciones. |
| [M09 — Mantenimiento del clúster](M09/) | Inventariar, respaldar, actualizar y recuperar Kubernetes y etcd. |
| [M10 — Helm, Kustomize y extensibilidad](M10/) | Empaquetar aplicaciones, personalizar manifiestos y entender la extensión de la API mediante CRD y controlador. |
| [M11 — RBAC y NetworkPolicy](M11/) | Aplicar mínimo privilegio y comprobar flujos de red permitidos y denegados. |
| [M12 — Ingress y Gateway API](M12/) | Publicar aplicaciones HTTP por hostname y ruta, distribuir tráfico entre versiones y diagnosticar referencias de backend. |
| [M13 — Troubleshooting](M13/) | Resolver incidencias de infraestructura y aplicaciones mediante diagnóstico, corrección mínima y pruebas funcionales. |

El material de preparación y simulacro de CKA (M14) está reservado y se proporcionará por separado si procede.

## Entorno del laboratorio

- Tres nodos propios, desechables y autorizados: un control plane (MASTER) y dos workers.
- Ubuntu 22.04.5 LTS amd64, acceso SSH y privilegios sudo.
- Conocimientos básicos de Linux, redes y contenedores.
- Solo IP privadas para las comunicaciones de las prácticas; no crear balanceadores ni recursos adicionales del proveedor.

### Versiones de referencia

| Componente | Versión o configuración |
|---|---|
| Kubernetes | 1.36.8 inicial; actualización a 1.37.4 en M09 |
| containerd | 2.3.6, cgroups v2, SystemdCgroup=true |
| Calico | v3.33.1, VXLAN Always, IPIP Never |
| Pod CIDR / Service CIDR | 192.168.0.0/16 / 10.96.0.0/12 |
| Docker / Compose / Buildx (solo worker2 en M00) | 29.10.2 / 2.40.3 / 0.39.1 |
| Metrics Server | v0.9.1 |
| Local Path Provisioner | v0.0.38 |
| Helm / Kustomize integrado | v4.3.3 / v5.8.1 |
| F5 NGINX Ingress Controller | 5.8.0, chart OCI 2.9.0 |
| NGINX Gateway Fabric | 2.9.0, Gateway API CRDs estándar del tag v2.9.0 |

Realiza el upgrade de Kubernetes únicamente cuando lo indique el instructor durante M09. No sustituyas las versiones fijadas por `latest`.

## Guías de referencia

- [Instalación de Kubernetes y preparación de nodos](Ejercicios/CKA-2026/Instalacion.md)
- [Docker y Docker Compose](Ejercicios/CKA-2026/Docker-Compose.md)
- [Mantenimiento, actualización y recuperación](Ejercicios/CKA-2026/Mantenimiento.md)

## Cómo está organizado el repositorio

Los directorios `M00/` a `M13/` son los puntos de entrada para navegar por las prácticas. [Ejercicios/](Ejercicios/) y `scripts/` contienen los archivos técnicos a los que enlazan los módulos. Se mantienen sus rutas originales para que los comandos de las guías y materiales del curso funcionen sin cambios.

No necesitas explorar los directorios técnicos para localizar una práctica: utiliza el índice de módulos.

## Normas de trabajo

- Trabaja exclusivamente en tu clúster de laboratorio autorizado, nunca en producción.
- Comprueba contexto, namespace, nodo y precondiciones antes de cada operación.
- No borres recursos ajenos, credenciales ni datos de otros ejercicios; conserva los respaldos.
- No consultes soluciones durante los intentos de diagnóstico; registra las evidencias y el resultado real.
- Las presentaciones y soluciones del instructor no forman parte de este repositorio.
