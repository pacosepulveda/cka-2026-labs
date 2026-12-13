# M09 — Mantenimiento del clúster (150 min con teoría)

**Solo clúster individual, desechable y autorizado.** MASTER y WORKER1/WORKER2 explícitos. Kubernetes inicial 1.36.8, objetivo 1.37.4; tres Ready. No usar en producción. No ejecutar bloques destructivos si falla una precondición. Procedimiento técnico de referencia: [Mantenimiento.md](Mantenimiento.md). Evidencia: P01 (documento interno del instructor).

## P09-A — Inventario, certificados y respaldo (20 min)
MASTER: comprobar contexto, nodos, API, workloads, PDB, recursos, disco y certificados mediante kubeadm certs check-expiration. Identificar versiones reales de etcd y herramientas de su imagen activa. No renovar certificados por defecto. Crear namespace cka-m09 únicamente si no existe, aplicar M09-test.yaml, esperar 2/2 y verificar HTTP/DNS desde un Pod mediante wget (comprobar herramienta; usar cliente previamente validado si falta). Guardar inventario y respaldo de etcd/configuración protegido, checksum verificado y copia externa segura si disponible. No guardar credenciales en repositorios. No continuar a P09-B si falla backup o falta espacio.

## P09-B — Upgrade secuencial (55 min)
Seguir sección Upgrade de Mantenimiento.md y los comandos de solución. MASTER: repo 1.37, kubeadm fijado, plan, transición etcd 3.6.8→3.6.11, nuevo backup verificado, imágenes y upgrade apply. Drenar master antes de actualizar kubelet/kubectl. Verificar Ready y uncordon. WORKER1 y luego WORKER2: actualizar kubeadm, upgrade node, drain desde MASTER, instalar kubelet/kubectl fijados y reiniciar. Validar versión, Ready, uncordon y carga testigo antes de pasar al siguiente. No usar --force general; no drenar ambos workers a la vez. Comprobar los add-ons realmente instalados. Si los controladores Ingress y Gateway API se han instalado en M12, verificar su recuperación; no instalar controladores ausentes ni recrear rutas de prácticas ya eliminadas. Si no se alcanza el estado esperado dentro del tiempo, parar en un estado saludable con apoyo del instructor y no comenzar restore.

## P09-C — Restauración de etcd (40 min)
**MASTER exclusivamente**, entorno individual, 3/3 Ready 1.37.4 y etcd 3.7.0. Ejecutar por bloques la sección Snapshot y recuperación de Mantenimiento.md, con IP privada y peer URL reales, backups y espacio suficiente. Confirmar ausencia de rutas y namespace de recuperación; no reutilizar restos de intentos anteriores.
1. Crear marcador, guardar UID y snapshot protegido; verificar checksum y status.
2. Preparar restauración offline en directorio nuevo usando etcdutl de imagen 3.7.0, bump-revision y mark-compacted; confirmar datos restaurados antes de eliminar marcador.
3. Tras autorización del instructor, detener static Pods en orden y confirmar contenedores detenidos, preservar datos anteriores, activar restauración y recuperar etcd/API/controladores.
4. Verificar UID y contenido del marcador, tres nodos Ready, carga testigo HTTP/DNS, métricas y add-ons presentes. Crear ConfigMap nuevo o escalar witness a una réplica y volver a dos para demostrar reconciliación posterior.
5. Eliminar únicamente cka-restore-test y cka-m09 cuando todo esté estable. Conservar backups y directorio anterior protegido hasta cierre del curso.

**Contingencia:** si falta tiempo o falla una puerta de aceptación, no forzar upgrade/restore. Instructor demuestra procedimiento con evidencia P01; registrar NOT RUN o FAIL en el alumno. No revertir automáticamente el directorio etcd después del revision bump. No instalar Headlamp ni abrir puertos administrativos.

**Estado:** upgrade y restore reales ensayados en P01; la secuencia docente completa y carga witness nuevas no ejecutadas. Copia externa y checksum del segundo snapshot histórico no confirmados; deben verificarse antes de proceder en cada clúster.
