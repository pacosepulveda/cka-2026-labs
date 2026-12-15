# M08 — Ejercicios complementarios

[Volver al módulo](../README.md)

Realiza los retos indicados por el instructor después de explicar los conceptos correspondientes. Trabaja desde MASTER, con contexto propio, tres nodos Ready y API operativa. Cada reto es independiente. Antes de crear un namespace comprueba que no existe; si existe, detente. Utiliza copias locales de los manifiestos de referencia. No modifiques etiquetas ni taints de nodos, prioridades del sistema, Metrics Server ni recursos AWS.

## E01 — Tres clases de calidad de servicio

En extra-m08-e01 crea tres Pods independientes con BusyBox 1.36 y un comando de espera, sin generar carga. Configura uno sin requests ni limits de CPU y memoria, otro con request de CPU 50m y memoria 32Mi y limits de CPU 100m y memoria 64Mi, y otro con requests y limits iguales (CPU 50m, memoria 32Mi). Consulta la configuración efectiva y la clase QoS de cada Pod. Comprueba que el namespace no tiene LimitRange que altere estos valores antes de empezar.

**Aceptación:** tres Pods Ready, identificación y justificación de las tres clases QoS. Explica por qué Guaranteed no implica inmunidad frente a fallos o desalojos.

## E02 — Presupuesto agregado del namespace

En extra-m08-e02 utiliza únicamente ResourceQuota y LimitRange de Ejercicios/CKA-2026/M08-scheduling.yaml (no incluyas el Pod selected). En la copia de ResourceQuota cambia únicamente el máximo agregado limits.cpu a 700m antes de aplicarla; conserva el resto de valores. Crea dos Pods BusyBox de espera sin declarar resources. Comprueba los valores inyectados y el consumo de cuota. Intenta admitir mediante dry-run server un tercer Pod con requests y limits de CPU de 250m, request de memoria 32Mi y limit de 128Mi. Identifica qué límite impide su admisión. Ajusta únicamente su request de CPU a 100m y repite dry-run server, sin persistir el tercer Pod.

**Aceptación:** dos Pods con recursos predeterminados, rechazo inicial por cuota de requests.cpu, segunda validación aceptada y ausencia del tercer Pod. Distingue rechazo de admisión de Pending.

## E03 — Afinidad obligatoria sin modificar nodos

En extra-m08-e03 crea un Pod BusyBox de espera con node affinity obligatoria que utilice kubernetes.io/hostname y el operador In, con un valor que no exista en las etiquetas de los nodos. Comprueba que el Pod queda Pending e identifica el motivo en los eventos. Prepara una copia corregida que permita cualquiera de los dos workers reales; elimina únicamente el Pod de este reto y recréalo con la afinidad corregida. No cambies etiquetas de nodos.

**Aceptación:** fallo de planificación documentado, Pod sustituto Ready en uno de los dos workers elegibles y explicación de por qué la condición no obliga a elegir un worker concreto.

## E04 — Trabajo finito y planificación periódica

En extra-m08-e04 prepara copias de los objetos de Ejercicios/CKA-2026/M08-batch.yaml: cambia su namespace al del reto y retira la afinidad específica del pool batch. Para el Job report-once establece tres completions y parallelism=1. Para report-cron conserva la planificación cada minuto y Forbid, pero limita el historial de Jobs exitosos a uno. Aplica ambos. Comprueba las tres finalizaciones satisfactorias del Job independiente y los logs de sus Pods. Observa al menos dos ejecuciones periódicas exitosas y comprueba la conservación del historial. Suspende el CronJob y verifica el campo suspend.

**Aceptación:** Job Complete con tres finalizaciones, evidencia de ejecuciones periódicas e historial exitoso reducido a uno una vez reconciliado; suspensión confirmada. Explica por qué suspender no cancela Jobs activos.

## E05 — Interpretar decisiones del HPA

Solo después de P08-C, verifica Metrics Server y top nodes. En extra-m08-e05 aplica Ejercicios/CKA-2026/M08-hpa.yaml sin aplicar M08-load.yaml. Espera al Deployment y a que HPA muestre una métrica conocida. Identifica request CPU, objetivo, mínimo, máximo y ventana de estabilización. Consulta top pods y describe hpa; compara métricas sin exigir igualdad exacta entre muestras.

Calcula las réplicas teóricas usando la fórmula de la diapositiva 19 para estos casos hipotéticos, manteniendo el HPA del manifiesto: (a) una réplica con uso medio 10m; (b) una réplica con uso medio 40m; (c) una réplica con uso medio 100m; (d) dos réplicas con uso medio de 10m por Pod. Aplica mínimo y máximo. Explica por qué el comportamiento real puede diferir del cálculo inmediato.

**Aceptación:** métricas operativas, configuración comprobada y cuatro cálculos justificados. No generes carga ni cambies el HPA o Metrics Server.

## Limpieza

Elimina exclusivamente el namespace creado para cada reto y tus copias locales. En E04 suspende primero el CronJob. Comprueba la desaparición del namespace, los tres nodos Ready y readyz. Conserva Metrics Server.
