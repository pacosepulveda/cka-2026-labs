# P03 — Arquitectura y conectividad

## Objetivos y preparación

Identificar los componentes del clúster y comprobar la red entre Pods del mismo nodo y de nodos distintos, así como el DNS interno y la configuración de Calico.

**MASTER:** todas las operaciones kubectl. **WORKER1 y WORKER2:** únicamente inspecciones locales por SSH. Necesitas los tres nodos Ready tras P02-A, acceso a nginx:1.28-alpine y los hostnames del laboratorio. Ejecuta desde la raíz del repositorio. Recurso: [M03-network.yaml](M03-network.yaml).

## P03-A — Componentes del clúster

1. Desde MASTER, lista los nodos y los Pods de kube-system con salida ampliada. Identifica IP, nodo y estado de cada componente.
2. Localiza kube-apiserver, etcd, kube-scheduler, kube-controller-manager, CoreDNS, kube-proxy y Calico (consulta también el namespace donde esté instalado Calico).
3. Inspecciona los manifiestos estáticos de /etc/kubernetes/manifests en MASTER sin modificarlos.
4. Compara los componentes del control plane con los que se ejecutan en los workers. Explica la función de cada uno y cuáles aparecen como Pods estáticos.

## P03-B — Desplegar los Pods de prueba

1. Comprueba que el namespace cka-m03 no existe; si existe, revisa su origen antes de continuar. Aplica Ejercicios/CKA-2026/M03-network.yaml, que incluye el namespace.
2. Consulta los Pods de cka-m03 y comprueba que están Ready. Utiliza -o wide para anotar sus IP y su nodo.

| Pod | Nodo esperado | IP observada |
| --- | --- | --- |
| web-w1 | kubernetes-worker1 | |
| web-w1b | kubernetes-worker1 | |
| web-w2 | kubernetes-worker2 | |

3. Inspecciona el manifiesto y explica cómo se consigue la colocación indicada. No cambies la planificación.
4. Mediante kubectl exec comprueba que wget está disponible en los contenedores. Si falta, consulta al instructor; no atribuyas el error a la red.

## P03-C — Conectividad directa entre Pods

Utiliza kubectl exec desde MASTER para iniciar las solicitudes HTTP con wget dentro del Pod origen. Usa las IP obtenidas en el apartado anterior como destino y el puerto 80. No crees Services para estas pruebas.

| Origen | Destino | Tipo | Resultado |
| --- | --- | --- | --- |
| web-w1 | IP de web-w1b | Mismo nodo | |
| web-w1 | IP de web-w2 | Entre nodos | |
| web-w2 | IP de web-w1 | Entre nodos, sentido inverso | |

1. Realiza las tres solicitudes y registra si recibes la página de NGINX.
2. Explica por qué una prueba en el mismo nodo no demuestra que la conectividad entre nodos funcione.
3. Si una conexión falla, comprueba primero las IP, Ready, el puerto y el resultado de la conexión inversa.

## P03-D — DNS interno

1. Desde uno de los Pods, comprueba que existe nslookup.
2. Resuelve kubernetes.default.svc.cluster.local y anota la IP.
3. Consulta el Service kubernetes del namespace default y compara su ClusterIP con la respuesta.
4. Si falta nslookup, registra la limitación y consulta con el instructor un cliente alternativo autorizado. No diagnostiques un fallo de CoreDNS a partir de una herramienta ausente.

## P03-E — Inspeccionar Calico y la red de los nodos

1. En MASTER consulta el IPPool de Calico y comprueba CIDR, vxlanMode=Always e ipipMode=Never.
2. Localiza los Pods Calico de ambos workers y consulta sus logs; relaciona cada Pod con su nodo.
3. Por SSH en WORKER1 y WORKER2, inspecciona interfaces mediante ip link/ip addr, rutas mediante ip route y el valor net.ipv4.ip_forward. Identifica vxlan.calico y las rutas relacionadas con las redes de Pods.
4. Explica cómo investigarías un fallo exclusivamente inter-nodo. Si procede, revisa con el instructor la comunicación UDP 4789 y los Security Groups, sin abrir reglas ni cambiar firewall o CNI.

## Validación y limpieza

Conserva el inventario de componentes, las IP/nodos de los tres Pods, las tres pruebas HTTP, el resultado DNS y la configuración VXLAN/IPIP. Elimina exclusivamente el namespace cka-m03 creado en esta práctica y verifica su desaparición. Comprueba tres nodos Ready y API readyz; conserva el clúster.

Las pruebas de referencia no sustituyen las evidencias de tu ejecución.
