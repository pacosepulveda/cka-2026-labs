# M00 — Docker y Docker Compose · Enunciado del alumno

## Objetivos y preparación

Trabajarás con imágenes, contenedores, redes y volúmenes de Docker, construirás una imagen propia y desplegarás una aplicación con Compose. Finalmente dejarás el nodo preparado para Kubernetes.

**Nodo:** exclusivamente `kubernetes-worker2`, antes de incorporarlo al clúster mediante kubeadm. Si ya forma parte del clúster, no repitas esta práctica sobre él.

- Tres EC2 individuales del alumno, Ubuntu 22.04.5 y discos de 30 GB.
- Acceso SSH y sudo en worker2 limpio.
- Preflight según [Instalacion.md](Instalacion.md) y repositorios APT según [Docker-Compose.md](Docker-Compose.md).
- Versiones fijadas: Docker 29.10.2, Compose 2.40.3, Buildx 0.39.1 y containerd 2.3.6. No instalar latest.
- No instalar Docker en MASTER ni WORKER1, añadir usuarios al grupo docker ni publicar puertos en todas las interfaces.

## P00-A — Instalación y primer contenedor

1. Conéctate por SSH a WORKER2. Comprueba hostname, versión de Ubuntu y si ya existen los paquetes o servicios Docker y containerd.
2. Si Docker no está instalado, sigue manualmente [Docker-Compose.md](Docker-Compose.md): respaldo de iptables, simulación APT, inspección de la simulación, instalación del conjunto de paquetes fijado y apt-mark hold. Detente si la simulación sustituye containerd o elimina paquetes inesperados.
3. Comprueba versiones de Docker, Compose y Buildx; ejecuta hello-world con sudo y consulta las imágenes y los contenedores existentes, incluidos los detenidos.
4. Explica qué diferencia existe entre la imagen hello-world y el contenedor que se ha ejecutado.
5. Crea un contenedor con estas características:

| Propiedad | Valor |
| --- | --- |
| Nombre | cka-web |
| Imagen | nginx:1.28-alpine |
| Modo | Segundo plano |
| Puerto publicado | 127.0.0.1:8081 |
| Puerto del contenedor | 80 |

6. Desde WORKER2, solicita HTTP a 127.0.0.1:8081 y verifica código 200. Consulta docker ps, logs e inspect; identifica imagen, IP interna y mapeo de puertos.
7. Detén y elimina solo cka-web. Comprueba que ya no existe y que la imagen sigue disponible.

## P00-B — Construcción de una imagen

1. Crea el directorio `$HOME/cka-docker-test/` y sitúate en él.
2. Crea index.html con el texto `Kubernetes CKA - Docker Test`.
3. Crea un Dockerfile basado en nginx:1.28-alpine que copie index.html a /usr/share/nginx/html/index.html. No incluyas credenciales.
4. Construye la imagen con el nombre y tag cka-web:local mediante docker build, usando ese directorio como contexto.
5. Lista imágenes y verifica el nuevo nombre y tag. Explica qué son el contexto de build y una capa de imagen.

## P00-C — Aplicación con Docker Compose

Crea en ese mismo directorio un fichero compose.yaml con estas características:

| Servicio | Imagen o construcción | Configuración |
| --- | --- | --- |
| web | Build local del Dockerfile | 127.0.0.1:8080:80 |
| redis | redis:7.4-alpine | redis-server --appendonly yes |
| redis | Volumen redis-data | Montado en /data |
| redis | Healthcheck | redis-cli ping |

1. Declara el volumen nombrado redis-data. No publiques el puerto Redis en el host.
2. Valida la definición con docker compose config antes del arranque.
3. Inicia los servicios en segundo plano con construcción de la imagen y espera de salud mediante las opciones de Compose descritas en la guía.
4. Consulta docker compose ps. Comprueba que web está activo y redis healthy.
5. Desde WORKER2, accede a http://127.0.0.1:8080 y comprueba HTTP 200 y tu texto personalizado.
6. Desde el servicio redis, utiliza redis-cli con el hostname redis para realizar PING; debe responder PONG. Guarda la clave course con valor CKA y comprueba que la escritura devuelve OK.
7. Reinicia únicamente el servicio redis. Cuando esté operativo, consulta la clave course sin volver a escribirla. Debe devolver CKA.
8. Inspecciona la red y el volumen creados por Compose; explica por qué el servicio redis se puede localizar por nombre y qué función tiene el volumen.

## P00-D — Diagnóstico

Si HTTP falla, comprueba el estado del servicio, sus logs, el mapeo de puertos y la respuesta desde loopback. Si Redis falla, verifica el nombre del servicio, healthcheck, red y logs. No borres el volumen para intentar solucionar un fallo. Una consulta nslookup afectada por dominios de búsqueda de EC2 puede devolver NXDOMAIN sin que ello demuestre por sí solo un fallo de la red Compose.

## P00-E — Limpieza y transición a Kubernetes

1. Sigue el bloque **Transición obligatoria** de [Docker-Compose.md](Docker-Compose.md), incluyendo captura de reglas iptables posterior a Docker, docker compose down con eliminación de volúmenes e imágenes locales del proyecto, detención y deshabilitación de Docker y reinicio del host.
2. Reconecta por SSH y verifica los criterios siguientes antes de incorporar WORKER2 al clúster.

| Comprobación | Resultado esperado |
| --- | --- |
| Docker y docker.socket | Inactivos |
| containerd | Activo |
| docker0 y reglas Docker residuales | Ausentes |
| FORWARD | Compatible con el preflight |
| net.ipv4.ip_forward | 1 |
| CRI RuntimeReady | true |
| CRI NetworkReady | false antes de instalar el CNI |
| SystemdCgroup | true |
| Sandbox | pause:3.10.2 |

No ejecutes docker system prune global, iptables -F, kubeadm reset ni borres rutas del runtime manualmente.

## Validación final

Conserva las versiones, el HTTP 200 de la web personalizada, PONG/OK/CKA de Redis y las evidencias de la transición. Solo si todas las comprobaciones son satisfactorias se considera WORKER2 preparado para M02. Si alguna falla, consulta al instructor antes de continuar.

El procedimiento se ha revisado contra el ensayo de referencia; registra tus resultados reales, no los des por obtenidos.
