# M09 — Mantenimiento del clúster

## Objetivos y condiciones de seguridad

Inventariar y respaldar el clúster, actualizar Kubernetes de 1.36.8 a 1.37.4 nodo a nodo y comprobar la recuperación de etcd.

**Solo en tu clúster individual, desechable y autorizado, bajo supervisión del instructor.** No ejecutar en producción. Utiliza [Mantenimiento.md](Mantenimiento.md) como procedimiento técnico de referencia. No improvises comandos de recuperación ni avances si falla alguna comprobación.

Comprueba tres nodos Ready, versión inicial 1.36.8 y espacio suficiente. Identifica los nodos MASTER, WORKER1 y WORKER2. No guardes credenciales ni snapshots en el repositorio.

## P09-A — Inventario, certificados y respaldo

### A.1. Registrar el estado inicial (MASTER)

1. Comprueba contexto activo, versión de cliente/servidor, nodos y API readyz.
2. Lista Pods, Deployments, DaemonSets y PodDisruptionBudgets de todos los namespaces. Identifica los add-ons realmente instalados.
3. Comprueba recursos y espacio de disco de cada nodo. Consulta kubeadm certs check-expiration en MASTER; registra caducidades y no renueves certificados por defecto.
4. Inspecciona la imagen activa de etcd y determina la versión real y las herramientas disponibles para snapshot y restauración.
5. Guarda el inventario en un fichero local protegido sin credenciales.

### A.2. Crear una carga testigo

1. Comprueba que cka-m09 no existe y créalo. Aplica [M09-test.yaml](M09-test.yaml) en ese namespace.
2. Identifica Deployment witness y Service witness. Comprueba dos réplicas Ready.
3. Desde un Pod, comprueba resolución del Service y acceso HTTP mediante wget. Si no está disponible, utiliza un cliente previamente validado por el instructor.
4. Registra el resultado para compararlo después de actualizar cada nodo.

### A.3. Respaldar

1. Sigue la sección de respaldo de Mantenimiento.md utilizando la versión de etcd y las rutas de configuración efectivas.
2. Crea un snapshot protegido y copia de la configuración requerida; comprueba el checksum y el estado del snapshot con las herramientas correspondientes.
3. Conserva una copia externa segura si está disponible. Verifica permisos, integridad y espacio libre.
4. No continúes con el upgrade si el respaldo falla, no se puede verificar o falta espacio.

## P09-B — Actualización secuencial

Sigue la [guía paso a paso de P09-B](../../M09/P09-B-Actualizacion.md), que incluye todos los comandos por nodo, y utiliza la sección Upgrade de [Mantenimiento.md](Mantenimiento.md) como referencia técnica. Sigue las instrucciones supervisadas del instructor. No sustituyas versiones, no uses --force general y no drenes ambos workers simultáneamente.

### B.1. Actualizar MASTER

1. Configura el repositorio de Kubernetes 1.37 e instala kubeadm en la versión fijada, siguiendo el procedimiento de hold/unhold.
2. Ejecuta el plan de actualización e identifica las versiones actuales y objetivo, incluida etcd.
3. Realiza la transición etcd 3.6.8→3.6.11 según la guía, genera un nuevo backup verificado y prepara las imágenes requeridas.
4. Ejecuta upgrade apply conforme a la guía. Comprueba API readyz y los componentes del control plane.
5. Aplica cordon y drain a MASTER según el procedimiento antes de actualizar kubelet/kubectl. Instala las versiones fijadas y reinicia kubelet.
6. Comprueba versión 1.37.4, Ready y aplica uncordon. Verifica API y la carga witness antes de continuar.

### B.2. Actualizar WORKER1 y WORKER2

Repite el siguiente bloque en WORKER1 y, solo tras aceptarlo, en WORKER2:

1. En el worker correspondiente configura repositorio 1.37 y actualiza kubeadm en la versión fijada.
2. Ejecuta kubeadm upgrade node conforme a la guía.
3. Desde MASTER aplica cordon y drain exclusivamente a ese worker; examina las cargas desplazadas y cualquier PDB que impida el drain.
4. En el worker instala kubelet y kubectl fijados y reinicia kubelet según la guía.
5. Desde MASTER comprueba que el worker está Ready en 1.37.4, aplica uncordon y confirma que no está SchedulingDisabled.
6. Verifica nuevamente witness 2/2 disponible y HTTP/DNS antes de pasar al siguiente nodo.

### B.3. Aceptación del upgrade

Comprueba los tres nodos Ready en 1.37.4, sin SchedulingDisabled, API readyz, CoreDNS, Calico y kube-proxy. Verifica métricas y almacenamiento si estaban instalados. Si Ingress o Gateway API ya existen, verifica su recuperación; no instales controladores ausentes ni recrees rutas eliminadas.

Compara las evidencias con el inventario inicial. Si una comprobación falla, detén el procedimiento en un estado saludable con apoyo del instructor. No inicies restore.

## P09-C — Restauración de etcd

**MASTER exclusivamente.** Operación supervisada. Requisitos: 3/3 nodos Ready en 1.37.4, etcd 3.7.0, espacio suficiente, backups verificados y ausencia de rutas y namespace de recuperación de intentos anteriores.

Sigue por bloques la sección Snapshot de etcd 3.7.0 y recuperación de [Mantenimiento.md](Mantenimiento.md), usando la IP privada y peer URL reales.

### C.1. Preparar una prueba recuperable

1. Crea el marcador de recuperación en cka-restore-test según la guía. Registra UID y contenido.
2. Genera el snapshot protegido; verifica checksum y status. Conserva los respaldos previos.
3. Prepara la restauración offline en un directorio nuevo mediante etcdutl de imagen 3.7.0, con bump-revision y mark-compacted según la guía.
4. Verifica que los datos restaurados existen antes de eliminar el marcador del clúster activo. Comprueba que el marcador ha desaparecido.

### C.2. Activar la recuperación

1. Obtén autorización del instructor antes de detener los static Pods.
2. Sigue exactamente el orden de parada de la guía y comprueba mediante CRI que los contenedores indicados han quedado detenidos.
3. Preserva el directorio de datos anterior; activa únicamente la restauración preparada y recupera etcd, API y controladores en el orden indicado.
4. No reviertas automáticamente el directorio de etcd tras el revision bump. Ante fallo, detente y consulta al instructor.

### C.3. Validar funcionalmente

1. Verifica API readyz, tres nodos Ready y recuperación de los componentes del sistema.
2. Consulta el marcador restaurado y compara su UID y contenido con los originales.
3. Comprueba witness 2/2 disponible, HTTP/DNS, métricas y add-ons presentes.
4. Demuestra que la reconciliación posterior funciona creando un ConfigMap nuevo de prueba o escalando witness a una réplica y regresando a dos.
5. Solo cuando todo esté estable, elimina exclusivamente cka-restore-test y cka-m09. Conserva los backups y directorio previo protegidos.

## Registro y cierre

| Fase | Evidencias requeridas |
| --- | --- |
| Inventario | Versiones, certificados, recursos, carga testigo |
| Respaldo | Snapshot, status y checksum verificados |
| Upgrade | Tres nodos 1.37.4 Ready y carga funcional después de cada nodo |
| Restore | Marcador con UID/contenido original, API y reconciliación |
| Cierre | Clúster saludable y respaldos conservados |

Registra PASS, FAIL o NOT RUN según tus resultados. Si una puerta de aceptación no se cumple, no fuerces operaciones: el instructor puede demostrar el procedimiento sin modificar tu clúster. No instales Headlamp ni abras puertos administrativos.

El upgrade y restore se ensayaron en el clúster de referencia; la secuencia completa con esta carga testigo requiere validación propia.
