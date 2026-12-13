# P03 — Arquitectura y conectividad (45 min de práctica, J2)

**Objetivo:** diferenciar componentes y demostrar HTTP directo en el mismo nodo y entre workers, DNS interno y configuración Calico. **Prerrequisitos:** P02-A PASS; nombres de nodos del baseline; acceso a la imagen nginx:1.28-alpine. **Nodo de ejecución:** MASTER para kubectl; WORKERS para inspección local.

Adaptación ligera de [Modulo3](../Modulo3/Ejercicios%20Modulo%203.md): tres Pods en lugar de seis netshoot, colocación determinista, sin pruebas obligatorias a Internet. Las herramientas de la imagen Alpine deben verificarse durante el ensayo.

1. MASTER: inspecciona componentes kube-system y manifiestos estáticos; identifica API, etcd, scheduler, controller manager, Calico y kube-proxy.
2. MASTER: aplica M03-network.yaml desde la raíz de la copia del repo. Espera Ready y comprueba nodos/IP de los tres Pods. Dos deben quedar en worker1, uno en worker2.
3. MASTER: mediante kubectl exec y wget, prueba HTTP a IP de Pod: web-w1 → web-w1b, web-w1 → web-w2 y web-w2 → web-w1. No usar Service en estas pruebas.
4. MASTER: comprueba DNS de kubernetes.default.svc.cluster.local mediante nslookup dentro de un Pod. Si la herramienta no existe, registra la limitación; no atribuyas el error a CoreDNS.
5. MASTER: inspecciona IPPool y logs Calico. WORKER1 y WORKER2: inspecciona vxlan.calico, rutas y forwarding. No cambies firewall ni configuración CNI.
6. Explica cómo distinguir un fallo local de uno inter-nodo. Verifica Security Groups y UDP 4789 si procede, sin abrir reglas globales.

**Validación:** tres Pods Ready, tres peticiones HTTP correctas, DNS interno resuelto, VXLAN Always/IPIP Never. **Limpieza (MASTER):** eliminar namespace cka-m03, verificar su desaparición y readyz. Mantener el clúster.

**Estado:** HTTP bidireccional y DNS demostrados en P01 con otros recursos de prueba; este manifiesto y la prueba local adicional pendientes de ejecución.
