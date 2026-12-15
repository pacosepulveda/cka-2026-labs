# P04 — Operación de la API y diagnóstico básico

## Objetivos

- Consultar los recursos disponibles en la API de Kubernetes.
- Diagnosticar problemas de ejecución de contenedores y de descarga de imágenes mediante el estado de los Pods, los eventos y los logs.
- Trabajar con namespaces, etiquetas, selectores y anotaciones.
- Generar y validar manifiestos sin crear recursos en el clúster.
- Comprobar cómo Kubernetes reconcilia el estado real de un Deployment con su estado deseado.

## Preparación

Realiza todos los ejercicios desde el nodo **MASTER**, utilizando tu propio kubeconfig y la copia local del repositorio de prácticas.

Sitúate en el directorio `Ejercicios/CKA-2026`. Los manifiestos necesarios son:

| Fichero | Uso |
| --- | --- |
| [M04-diagnostico.yaml](M04-diagnostico.yaml) | P04-A: cuatro Pods con distintos comportamientos |
| [M04-aplicacion.yaml](M04-aplicacion.yaml) | P04-B: Deployments de una aplicación de ejemplo |

Antes de comenzar:

- Comprueba que puedes comunicarte con la API de Kubernetes y que los tres nodos están en estado `Ready`.
- Verifica el contexto activo y asegúrate de que corresponde a tu clúster.
- Comprueba que has completado la limpieza de P03.
- Utiliza explícitamente el namespace correspondiente en las operaciones sobre recursos, salvo cuando se indique que debes modificar el namespace del contexto.

No modifiques recursos del sistema ni elimines namespaces que no hayas creado en esta práctica.

---

## P04-A — Diagnóstico de problemas en Pods

### Escenario

Un equipo de desarrollo ha desplegado varios componentes de una aplicación. Algunos funcionan correctamente y otros presentan problemas. Como administrador del clúster, debes determinar qué sucede en cada componente y obtener evidencias que permitan explicar el origen de los errores.

### A.1. Consultar la API y preparar el entorno

1. Identifica el contexto activo de kubectl.
2. Lista los nodos y comprueba su estado.
3. Consulta los recursos disponibles en la API mediante `kubectl api-resources`. Localiza los tipos de recurso Pod, Namespace y Deployment e identifica cuáles pertenecen a un namespace.
4. Comprueba si existe el namespace `m4-diagnostico`. Si no existe, créalo. Si ya existe, revisa su contenido antes de continuar y consulta con el instructor si no lo reconoces. No elimines ni reutilices recursos ajenos.
5. Comprueba que el namespace está disponible.

### A.2. Desplegar los componentes de la aplicación

1. Aplica el fichero `M04-diagnostico.yaml` en el namespace `m4-diagnostico`, sin modificar su contenido.
2. Lista los Pods de ese namespace utilizando la salida habitual y la salida ampliada (`-o wide`).
3. Identifica los cuatro Pods creados: `m4-web-ok`, `m4-log-generator`, `m4-crashloop` y `m4-image-error`.
4. Anota para cada Pod los valores de READY, STATUS y RESTARTS, así como el nodo asignado.

El manifiesto contiene errores intencionados. No trates de corregirlos: el objetivo es diagnosticar su causa.

### A.3. Investigar los errores

1. Utiliza `kubectl describe` para examinar individualmente los Pods que no funcionan correctamente.
2. Para cada uno, identifica el nombre del contenedor, la imagen solicitada, su estado actual, el motivo del fallo y los eventos relacionados.
3. En el contenedor que se reinicia, localiza también el estado de la ejecución anterior y el código de salida, si están disponibles.
4. Consulta los eventos del namespace y relaciónalos con cada uno de los Pods afectados.
5. Completa una tabla como la siguiente con los datos que hayas observado:

| Pod | READY / STATUS | Reinicios | Motivo observado | Evidencia |
| --- | --- | --- | --- | --- |
| m4-web-ok | | | | |
| m4-log-generator | | | | |
| m4-crashloop | | | | |
| m4-image-error | | | | |

Responde a estas preguntas:

- ¿Qué diferencia existe entre un contenedor que consigue arrancar pero termina con error y uno que no consigue descargar su imagen?
- ¿Por qué no basta con consultar la columna STATUS para determinar la causa del problema?
- ¿Qué evidencia permite distinguir un tag inexistente de un problema de conectividad con el registro de imágenes?

### A.4. Consultar los logs

1. Obtén únicamente las últimas diez líneas de los logs del contenedor `logger`, perteneciente al Pod `m4-log-generator`.
2. Identifica los mensajes informativos y de advertencia emitidos por el proceso.
3. Consulta los logs del contenedor `worker` del Pod `m4-crashloop`.
4. Cuando ese contenedor haya registrado al menos un reinicio, utiliza la opción `--previous` para consultar los logs de su ejecución anterior. Identifica el mensaje que precede a la finalización del proceso.
5. Intenta consultar los logs del contenedor `app` de `m4-image-error`. Explica el resultado a partir de las evidencias del apartado anterior.

### A.5. Ejecutar un comando dentro de un contenedor

1. Utiliza `kubectl exec` para ejecutar el comando `nginx -v` dentro del contenedor `web` del Pod `m4-web-ok`.
2. Anota la versión de NGINX obtenida.
3. Explica por qué puedes ejecutar un comando en ese contenedor y por qué esta operación no permite solucionar de forma permanente un error en la imagen de un Pod.

### A.6. Comprobar los resultados y limpiar

Antes de eliminar los recursos, verifica que has podido observar:

- Los Pods `m4-web-ok` y `m4-log-generator` en estado Running y Ready.
- El fallo de ejecución de `m4-crashloop`, con reinicios y código de salida 1.
- El fallo de descarga de `m4-image-error`, normalmente reflejado como ErrImagePull o ImagePullBackOff cuando el registro es accesible y el tag solicitado no existe.
- Los logs del generador y de la ejecución anterior del contenedor que falla.
- La versión de NGINX obtenida desde el contenedor.

Si también fallan las descargas de imágenes de los Pods sanos, investiga la conectividad y los eventos antes de atribuir los fallos al tag inexistente.

Conserva las evidencias obtenidas, elimina exclusivamente el namespace `m4-diagnostico` creado para esta práctica y verifica que ya no existe.

---

## P04-B — Namespaces, selección y reconciliación

### Escenario

Una organización necesita desplegar la misma aplicación en dos entornos independientes: desarrollo y producción. Cada entorno dispondrá de un frontend con dos réplicas y un backend con una réplica.

Debes desplegar ambos entornos, identificar los recursos mediante etiquetas, añadir información administrativa y comprobar cómo Kubernetes mantiene el estado deseado de una aplicación.

### B.1. Crear los entornos y desplegar la aplicación

1. Comprueba que no existen los namespaces `m4-dev` y `m4-prod`. Si alguno existe, revisa su contenido y consulta con el instructor antes de reutilizarlo.
2. Crea los dos namespaces.
3. Aplica el mismo fichero `M04-aplicacion.yaml`, sin modificarlo, en cada namespace.
4. Consulta el estado del rollout de los Deployments `portal-frontend` y `portal-backend` en ambos entornos.
5. Lista los Deployments y los Pods de cada namespace. Comprueba que cada Deployment dispone del número de réplicas disponibles solicitado.

El resultado esperado antes de crear otros recursos es:

| Namespace | Deployment | Réplicas disponibles |
| --- | --- | ---: |
| m4-dev | portal-frontend | 2 |
| m4-dev | portal-backend | 1 |
| m4-prod | portal-frontend | 2 |
| m4-prod | portal-backend | 1 |

Comprueba que existen seis Pods portal Ready en total. Observa que los Deployments tienen los mismos nombres en ambos namespaces.

### B.2. Seleccionar recursos mediante etiquetas

1. Lista los Pods de `m4-dev` mostrando sus etiquetas (`--show-labels`).
2. Utiliza un selector que combine `app=portal` y `tier=frontend` para obtener exclusivamente los dos Pods frontend de desarrollo.
3. Utiliza un selector que combine `app=portal` y `tier=backend` para obtener exclusivamente el Pod backend de producción.
4. Utiliza un selector basado en conjuntos, con el operador `in`, que seleccione los Pods portal cuyo tier sea frontend o backend. Realiza la consulta en `m4-dev` y comprueba que devuelve tres Pods.
5. Repite la consulta anterior en `m4-prod`.

Explica por qué un mismo selector puede devolver recursos distintos dependiendo del namespace en el que se ejecuta la consulta.

### B.3. Añadir etiquetas a los Deployments

1. Utiliza `kubectl label` para añadir la etiqueta `entorno=desarrollo` a los dos Deployments de `m4-dev`.
2. Añade la etiqueta `entorno=produccion` a los dos Deployments de `m4-prod`.
3. Lista los Deployments con sus etiquetas y verifica los valores asignados.
4. Utiliza selectores para comprobar que puedes identificar los Deployments de cada entorno mediante la nueva etiqueta.
5. Lista los Pods de ambos namespaces mostrando sus etiquetas. Comprueba si la nueva etiqueta está presente también en ellos.
6. Consulta la definición YAML de uno de los Deployments y compara `metadata.labels` con `spec.template.metadata.labels`.

Explica la diferencia entre etiquetar el objeto Deployment y etiquetar los Pods que crea. No modifiques la plantilla de Pods ni el selector del Deployment en este apartado.

### B.4. Añadir una anotación

1. Añade al Deployment `portal-frontend` de `m4-dev` una anotación con los siguientes datos:

   - Clave: `curso.kubernetes.io/nota`
   - Valor: `Frontend del entorno de desarrollo`

2. Consulta la descripción o la representación YAML del Deployment y comprueba que la anotación se ha almacenado correctamente.
3. Verifica que las etiquetas del Deployment siguen siendo las mismas.
4. Explica qué diferencia existe entre una etiqueta y una anotación y cuál de ellas puede utilizarse para seleccionar objetos mediante los selectores de etiquetas.

### B.5. Modificar el namespace del contexto activo

1. Identifica el contexto activo de kubectl y anota su nombre.
2. Consulta la configuración de ese contexto y registra el valor original de su campo namespace. Distingue entre un namespace configurado explícitamente y la ausencia del campo, en cuyo caso se utiliza default.
3. Configura `m4-dev` como namespace del contexto activo, sin cambiar de contexto ni de clúster.
4. Ejecuta una consulta de Deployments sin especificar el parámetro namespace y comprueba qué recursos aparecen.
5. Repite la consulta especificando explícitamente `m4-prod`. Comprueba qué entorno prevalece.
6. Restaura la configuración original del contexto. Si el campo namespace no existía, elimina el campo que añadiste en vez de establecerlo explícitamente a default.
7. Verifica que el contexto activo y su configuración coinciden con los registrados al inicio del apartado.

### B.6. Generar y validar un manifiesto con dry-run

Vas a incorporar un tercer Deployment, únicamente en el entorno de desarrollo, con estas características:

| Propiedad | Valor |
| --- | --- |
| Nombre | demo |
| Namespace | m4-dev |
| Imagen | nginx:1.28-alpine |
| Réplicas | 1 |
| Fichero a generar | m4-demo.yaml |

1. Comprueba que no existe un Deployment llamado `demo` en `m4-dev`. Si existe, revisa su origen antes de continuar.
2. Utiliza el comando imperativo de creación de Deployments con las opciones `--dry-run=client` y `-o yaml` para generar la definición y guardarla en `m4-demo.yaml`, sin crear el Deployment.
3. Revisa el contenido del fichero e identifica los campos apiVersion, kind, metadata.name, spec.replicas, spec.selector y spec.template.
4. Comprueba mediante una consulta al clúster que el Deployment todavía no existe.
5. Valida el fichero contra la API de Kubernetes mediante `kubectl apply` con la opción `--dry-run=server`, especificando el namespace `m4-dev`.
6. Vuelve a comprobar que el Deployment no existe.
7. Si la validación es satisfactoria, aplica el fichero realmente en `m4-dev`.
8. Consulta el estado del rollout y comprueba que el Deployment tiene una réplica disponible y un Pod Ready.

Explica la diferencia entre generar un manifiesto con dry-run client, validarlo con dry-run server y aplicarlo sin dry-run.

### B.7. Comprobar la reconciliación de un Deployment

1. Identifica el Pod perteneciente al Deployment `demo` en `m4-dev`. Utiliza las etiquetas definidas en el selector de ese Deployment.
2. Anota el nombre del Pod y su UID (`metadata.uid`). Identifica también su ReplicaSet propietario mediante `metadata.ownerReferences`.
3. Elimina exclusivamente ese Pod, sin eliminar ni modificar el Deployment o el ReplicaSet.
4. Consulta los Pods asociados al Deployment e identifica el nuevo Pod creado por Kubernetes.
5. Anota el nombre y UID del nuevo Pod. Comprueba que su UID es diferente del anterior.
6. Verifica que el Deployment vuelve a disponer de una réplica disponible y que el nuevo Pod está Ready.

Responde a estas preguntas:

- ¿Por qué se crea un nuevo Pod después de eliminar el anterior?
- ¿Qué recurso establece el número deseado de réplicas y qué recurso controla directamente los Pods?
- ¿Por qué el UID demuestra que se trata de un objeto diferente y no de la recuperación del mismo Pod?

### B.8. Comprobar los resultados y limpiar

Antes de finalizar, comprueba que has realizado todas las operaciones y conservado las evidencias necesarias:

- Los dos entornos disponían de sus tres Pods portal Ready.
- Los selectores devolvían los recursos correspondientes a cada entorno y componente.
- Los Deployments tenían sus etiquetas de entorno y el frontend de desarrollo su anotación.
- El contexto original quedó restaurado.
- Ninguna operación dry-run creó el Deployment demo.
- La eliminación del Pod demo provocó su sustitución por otro con un UID diferente.

Elimina exclusivamente los namespaces `m4-dev` y `m4-prod` creados para esta práctica. Comprueba que ambos han desaparecido y que el contexto conserva su configuración original. Puedes eliminar también el fichero local `m4-demo.yaml` si no necesitas conservarlo.

---

## Criterios de finalización

La práctica se considera completada cuando puedes explicar, apoyándote en los resultados obtenidos en tu clúster:

- Cómo diagnosticar un error de ejecución y diferenciarlo de un error de descarga de imagen.
- Cómo recuperar logs y ejecutar comandos en un contenedor.
- Cómo los namespaces y los selectores permiten delimitar las operaciones de administración.
- Qué diferencia existe entre las etiquetas de un Deployment, las de su plantilla de Pods y las anotaciones.
- Cómo funcionan los modos dry-run y por qué no persisten los recursos.
- Cómo Kubernetes reconcilia las réplicas de un Deployment cuando se elimina uno de sus Pods.

Verifica finalmente que no quedan los namespaces de esta práctica y que no has alterado el contexto original ni los recursos de otros ejercicios.
