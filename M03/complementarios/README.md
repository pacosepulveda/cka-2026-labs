# M03 — Ejercicios complementarios

[Volver al módulo](../README.md)

Realiza únicamente los retos que indique el instructor, después de explicar los conceptos correspondientes. Trabaja en tu clúster autorizado. No modifiques componentes del sistema, CNI, firewall ni manifiestos estáticos. Cada reto es independiente. E05 reutiliza el manifiesto P03: ejecútalo solo cuando la práctica P03 haya terminado y su namespace haya sido eliminado.

## E01 — Inventario de direccionamiento

Sin acceder por SSH, identifica las IP internas de los tres nodos, las IP de los Pods del sistema y las IP virtuales de los Services del sistema que dispongan de ClusterIP. Clasifica las direcciones en los tres espacios estudiados. Identifica el Service de DNS y el Service kubernetes.

**Aceptación:** inventario con ejemplos de los tres espacios y explicación de sus diferencias. No se crean recursos.

## E02 — Estado y salud del clúster

Un compañero afirma que tener los tres nodos Ready garantiza que el control plane funciona perfectamente. Obtén evidencias de las condiciones de los nodos, de la salud y disponibilidad del API Server mediante livez y readyz y del estado de los Pods de sistema. Explica qué comprobaciones no demuestran por sí mismas la salud de todo el clúster.

**Aceptación:** evidencias de los tres niveles y explicación de sus límites. No se crean recursos.

## E03 — Tres perspectivas del control plane

En MASTER, identifica los cuatro componentes principales del control plane desde los manifiestos estáticos, desde los sandboxes y contenedores visibles con crictl y desde los mirror Pods de kube-system. Relaciona los componentes por sus nombres y explica qué componente gestiona su ejecución local.

**Aceptación:** correspondencia de los cuatro componentes en las tres perspectivas. No se crean recursos ni se modifica ningún manifiesto.

## E04 — Evidencias de la red Calico

Desde MASTER, identifica la configuración de los IPPools y los bloques de direcciones asociados a los nodos mediante los recursos de Calico estudiados. Desde cada worker, comprueba la interfaz vxlan.calico, la tabla de rutas y el estado de IP forwarding. Explica qué papel cumple cada elemento en la comunicación entre nodos.

**Aceptación:** evidencias de los dos workers, modo VXLAN/IPIP y forwarding; distinguir direccionamiento y encapsulación. No se crean recursos ni se modifican rutas.

## E05 — DNS: distinguir nombre inexistente de fallo del servidor

Comprueba que cka-m03 no existe; si existe, detente y consulta al instructor. Aplica Ejercicios/CKA-2026/M03-network.yaml desde la raíz del repositorio y espera a que sus Pods estén Ready. Desde web-w1, examina resolv.conf y consulta kubernetes.default.svc.cluster.local y después no-existe-extra-m03-e05.default.svc.cluster.local (comprueba primero que no existe ese Service). Identifica el servidor consultado y compara las respuestas. Si nslookup no está disponible, registra la limitación y consulta al instructor.

**Aceptación:** resolución válida del primer nombre, respuesta negativa del segundo y explicación de la diferencia entre NXDOMAIN y timeout. No modifiques CoreDNS.

**Limpieza:** elimina exclusivamente el namespace cka-m03 creado para este reto, verifica su desaparición y readyz.
