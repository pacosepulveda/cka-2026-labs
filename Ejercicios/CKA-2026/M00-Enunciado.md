# M00 — Docker y Docker Compose · Enunciado del alumno

**Duración:** 120 minutos de módulo, combinando explicación y práctica. **Nodo:** exclusivamente `kubernetes-worker2`, ANTES de `kubeadm join`. **Estado de este documento:** creado y revisado contra el ensayo del 12-12-2026; no ejecutado de extremo a extremo como esta guía.

## Objetivos
- Diferenciar imagen, contenedor, runtime, red y volumen.
- Ejecutar, inspeccionar y construir un contenedor Docker.
- Declarar y verificar una aplicación con Docker Compose V2.
- Comprobar persistencia, conectividad por DNS y limpieza.
- Dejar `worker2` preparado para integrarse mediante containerd/CRI.

## Prerrequisitos
- Tres EC2 individuales del alumno, Ubuntu 22.04.5 y discos de 30 GB.
- Acceso SSH y `sudo` en worker2 limpio, sin clúster ya configurado.
- Preflight del [procedimiento de instalación](Instalacion.md). Docker solo en worker2.
- Repositorios APT Docker preparados conforme al [ensayo](Docker-Compose.md), sin conflictos entre `containerd.io` y `containerd`.
- Versiones congeladas: Docker 29.10.2, Compose 2.40.3, Buildx 0.39.1, containerd 2.3.6. No instalar `latest`.

> **Regla:** no instalar Docker en master ni en worker1. No añadir el usuario al grupo `docker` (equivale a privilegios elevados). No exponer los puertos a `0.0.0.0`.

## Tarea 1 — Preflight y Docker (worker2)
1. Comprueba nombre y versión de Ubuntu, estado de containerd, Docker y Compose.
2. Si Docker no está instalado, sigue **exactamente** [Docker-Compose.md](Docker-Compose.md): copia de iptables, simulación APT, inspección de la simulación, instalación del conjunto de paquetes fijados y `apt-mark hold`. Detén el procedimiento si la simulación reemplaza containerd o elimina paquetes inesperados.
3. Ejecuta `hello-world` y explica la diferencia entre imagen y contenedor.
4. Inicia `nginx:1.28-alpine` con el nombre `cka-web`, publica `127.0.0.1:8081:80`, verifica HTTP desde worker2, examina logs e inspect, y elimina este contenedor.

**Evidencia:** versión Docker/Compose, ejecución exitosa de hello-world, HTTP 200 y ausencia de `cka-web` al finalizar.

## Tarea 2 — Build de una imagen (worker2)
1. Crea `$HOME/cka-docker-test/` y un fichero `index.html` con el texto `Kubernetes CKA - Docker Test`.
2. Crea un Dockerfile basado en `nginx:1.28-alpine` que copie ese archivo a la ruta de documentos de NGINX.
3. Ejecuta `sudo docker build -t cka-web:local .`, comprueba la imagen y explica el contexto de build.

**Evidencia:** imagen `cka-web:local` y Dockerfile sin secretos.

## Tarea 3 — Compose V2 (worker2)
1. Crea `compose.yaml` con servicio `web` construido localmente (puerto `127.0.0.1:8080:80`), servicio `redis` con imagen `redis:7.4-alpine`, `redis-server --appendonly yes`, volumen `redis-data:/data` y healthcheck `redis-cli ping`.
2. Ejecuta `sudo docker compose config` antes del arranque.
3. Inicia la aplicación con `sudo docker compose up -d --build --wait` y comprueba su estado.
4. Comprueba HTTP 200 desde worker2 y la respuesta `PONG` de Redis a través del nombre `redis`.
5. Guarda `course=CKA` en Redis, reinicia solamente Redis y comprueba que recupera `CKA`.

**Evidencia:** Compose config válido, dos servicios, HTTP 200, `PONG`, `OK` y `CKA`. **No** hace falta abrir puertos en AWS.

## Tarea 4 — Diagnóstico guiado (worker2)
- Si `curl` falla, localiza el contenedor, revisa el mapeo de puerto, `docker compose ps`, `docker compose logs` y la respuesta desde loopback.
- Si Redis no responde, verifica nombre del servicio, estado del healthcheck y los logs; no borres el volumen hasta recuperar la prueba.
- Explica por qué el error `NXDOMAIN` en una consulta `nslookup` afectada por el dominio de búsqueda de EC2 no demuestra por sí solo un fallo de la red Compose.

## Tarea 5 — Limpieza y transición a Kubernetes (worker2)
1. Ejecuta el bloque **Transición obligatoria** de [Docker-Compose.md](Docker-Compose.md), incluida la captura de reglas iptables posterior a Docker, el `down --volumes --rmi local`, la detención/deshabilitación de Docker y el reinicio del host.
2. Tras reconectar por SSH, comprueba: Docker y socket inactivos, containerd activo, ausencia de `docker0` y reglas Docker residuales, FORWARD compatible con el preflight, `net.ipv4.ip_forward=1`, RuntimeReady=true y NetworkReady=false (aún no hay CNI), SystemdCgroup=true, sandbox `pause:3.10.2`.
3. **Solo si todas las comprobaciones se cumplen**, considera worker2 apto para `kubeadm join` en M02.

**No ejecutar:** `docker system prune` global, `iptables -F`, `kubeadm reset` o borrado manual de rutas del runtime.

## Validación final
| Resultado | Criterio |
| --- | --- |
| PASS Docker | Docker 29.10.2, Compose 2.40.3, Buildx 0.39.1 |
| PASS Web | HTTP 200 por 127.0.0.1:8080 durante el laboratorio |
| PASS Redis | PONG y recuperación de CKA tras restart |
| PASS Limpieza | Volumen/redes de Compose eliminados; Docker detenido |
| PASS Transición | CRI listo, sin restos de Docker que interfieran con CNI |

Ante un FAIL, detener la incorporación a Kubernetes y consultar al instructor. **La prueba histórica PASS corresponde al ensayo de referencia, no a cada nueva ejecución del alumno.**
