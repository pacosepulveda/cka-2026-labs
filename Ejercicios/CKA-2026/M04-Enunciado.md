# P04 — Operación de la API y diagnóstico básico (75 min con teoría)

**Nodo:** MASTER, desde la raíz de la copia local del repositorio. **Prerrequisitos:** tres nodos Ready, API disponible, P03 limpio, kubeconfig del alumno. No usar credenciales ajenas. Imágenes reutilizadas: nginx:1.28-alpine y busybox:1.36; tag inexistente intencional en P04-A.

## P04-A — Diagnóstico (20 min)

Objetivo: distinguir problemas de ejecución y descarga y recuperar evidencias. Adaptado de Modulo4/EjerciciosPropuestos/Ejercicio01.

1. Comprueba contexto, nodos y recursos de API. Crea el namespace m4-diagnostico únicamente si no existe; si existe, detenerse y revisar antes de reutilizarlo.
2. Aplica M04-diagnostico.yaml en dicho namespace.
3. Identifica los dos Pods sanos, el contenedor que termina repetidamente y el que no puede descargar imagen. Usa get -o wide, describe y eventos; anota el motivo observado, no solo el STATUS.
4. Consulta últimas 10 líneas del generador y logs anteriores del contenedor que falla cuando tenga al menos un reinicio.
5. Ejecuta nginx -v dentro de m4-web-ok, contenedor web. Explica por qué exec no soluciona permanentemente una imagen defectuosa.
6. Registra evidencias y elimina exclusivamente m4-diagnostico. Verifica desaparición del namespace.

Resultado esperado: m4-web-ok y m4-log-generator Running/Ready; m4-crashloop con reinicios y exit 1; m4-image-error con ErrImagePull o ImagePullBackOff por tag inexistente si el registry está accesible. Si otros Pods fallan al descargar, investigar conectividad antes de atribuirlo al tag.

## P04-B — Namespaces, selección y reconciliación (25 min)

Objetivo: aplicar el mismo manifiesto a dos entornos y seleccionar objetos de forma segura. Adaptado de Modulo4/EjerciciosPropuestos/Ejercicio02.

1. Comprueba que m4-dev y m4-prod no existen antes de crearlos. Crea ambos namespaces y aplica M04-aplicacion.yaml en cada uno. Espera rollout de portal-frontend y portal-backend.
2. Lista frontend en desarrollo y backend en producción por etiquetas app=portal,tier=frontend/backend. Prueba selector de conjunto. Resultado esperado: dos frontend y un backend por namespace.
3. Etiqueta los Deployments de desarrollo con entorno=desarrollo y los de producción con entorno=produccion. Comprueba si esas etiquetas aparecen en los Pods.
4. Añade annotation curso.kubernetes.io/nota al frontend de desarrollo. Comprueba su valor y explica la diferencia con una label.
5. Guarda namespace previo y contexto actual, cambia temporalmente al namespace m4-dev, comprueba los resultados y restaura el valor previo (incluso si no estaba definido).
6. Genera un Deployment demo con nginx:1.28-alpine mediante dry-run client y salida YAML; revisa apiVersion, kind y spec. Valida con dry-run server sin persistir, aplica, espera rollout y comprueba readyReplicas.
7. Elimina un Pod del Deployment demo, guardando UID anterior. Comprueba que el reemplazo posee UID diferente y el Deployment vuelve a estar disponible.
8. Elimina exclusivamente m4-dev y m4-prod; verifica que no existen y que el contexto original está restaurado.

**Criterios:** evidencia de diagnóstico, seis Pods portal Ready antes de demo, etiquetas correctas en objetos, annotation consultable, dry-run sin persistencia, reconciliación por UID y limpieza.

**Estado:** creado y revisado frente a ejercicios originales y baseline. No se ha ejecutado esta secuencia M04 en EC2. Los resultados son esperados, no evidencias de un nuevo ensayo.
