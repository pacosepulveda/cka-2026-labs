# M09 — Ejercicios complementarios

[Volver al módulo](../README.md)

Realiza únicamente los retos indicados por el instructor después de explicar las diapositivas correspondientes. Trabaja sobre tu clúster individual autorizado. Todos los retos son de inspección o análisis: no ejecutes upgrades, renovaciones, cordon, drain, restauraciones ni cambios de configuración. No generes nuevos snapshots ni borres respaldos. No muestres claves, credenciales ni contenido de Secrets. Registra el estado real y comunica cualquier anomalía al instructor.

## E01 — Inventario de versiones y secuencia de mantenimiento

Desde MASTER y mediante SSH a cada worker, identifica las versiones de kubeadm, kubelet y kubectl, las versiones de paquetes instalados y los paquetes retenidos. Desde MASTER identifica la versión del servidor API y de los kubelets registrados.

Analiza tres estados hipotéticos durante el paso de 1.36.8 a 1.37.4: (a) API 1.36.8 y worker kubelet 1.37.4; (b) API 1.37.4 y worker kubelet 1.36.8; (c) API y kubelets 1.37.4. Identifica qué estado incumple la regla estudiada de version skew y ordena las actuaciones para actualizar los tres nodos sin intervenir simultáneamente en ambos workers.

**Aceptación:** inventario de los tres nodos, diagnóstico justificado de los tres estados y secuencia de actualización coherente con el módulo.

## E02 — Auditoría de certificados

En MASTER consulta la caducidad de los certificados administrados por kubeadm. Identifica el certificado del API Server, uno de etcd y un certificado de cliente de un kubeconfig; compara fechas y validez restante con sus autoridades certificadoras. Identifica si hay certificados gestionados externamente según la salida obtenida. Explica por qué renovar indiscriminadamente los certificados no es una respuesta adecuada a cualquier incidencia y por qué esta consulta no es un inventario completo de toda la PKI del clúster.

**Aceptación:** informe con nombres, fechas y validez restante reales, diferencias entre certificados y CA, y límites de la comprobación. No renueves certificados.

## E03 — Salud de etcd y alcance de la recuperación

En MASTER identifica el static Pod de etcd, su imagen y las versiones de etcdctl y etcdutl disponibles dentro de ella. Consulta la salud y el estado del endpoint local mediante los comandos TLS estudiados. Explica el impacto de perder el único miembro de etcd y clasifica estos elementos según se recuperen mediante snapshot de etcd, respaldo de configuración de Kubernetes o respaldo separado de datos de aplicación: definición de un Deployment, definición de un PVC, contenido de un volumen persistente, datos de un Secret y manifiestos estáticos del host.

**Aceptación:** evidencias de versión, salud y estado de etcd, más clasificación razonada. No modifiques etcd ni consultes valores de claves almacenadas.

## E04 — Puerta de aceptación de un respaldo

Solo después de crear el respaldo inicial de P09-A, inspecciona /var/backups/cka/pre-368 desde MASTER. Comprueba existencia, tamaño no nulo, permisos y checksum de etcd.db y config.tar.gz mediante SHA256SUMS. No abras ni copies su contenido. Si se completó el segundo respaldo pre-3611, repite sobre él.

Explica qué demuestra un checksum correcto, qué no demuestra y qué decisión tomarías si faltara un archivo, fallara un checksum o no hubiera espacio suficiente para la recuperación.

**Aceptación:** verificación de los respaldos existentes y decisión razonada de continuar o detener el mantenimiento. No crees, modifiques ni elimines respaldos.

## E05 — Evaluar un drenado sin ejecutarlo

Desde MASTER inspecciona los Pods asignados a cada worker, sus propietarios y los PodDisruptionBudgets existentes. Identifica qué Pods corresponden a DaemonSets y si hay Pods sin controlador. Explica qué sucedería durante un drain en cuatro casos hipotéticos: Pod de DaemonSet, Pod independiente, Pod con datos en emptyDir y Pod protegido por un PDB que no admite interrupciones en ese momento. Considera además qué ocurriría con una aplicación que depende de un PV local del nodo intervenido.

**Aceptación:** inventario real de ambos workers y análisis de los cinco casos, con las precauciones y comprobaciones necesarias antes de intervenir en el segundo worker. No ejecutes cordon, drain ni uncordon.

## Cierre

No se crean recursos de Kubernetes ni se modifican archivos del sistema. Comprueba los tres nodos y readyz al terminar. Conserva todos los respaldos de P09.
