# M13 — Taller de troubleshooting (225 min)

MASTER para kubectl; SSH al nodo indicado exclusivamente en T01/T02. Clúster individual desechable, autorizado, tres Ready, Kubernetes 1.37.4, Calico y DNS sanos. Local Path y NGF necesarios para T05/T07. Los escenarios son independientes. No consultar soluciones durante el intento. El instructor prepara los fallos de infraestructura; nunca introducir dos a la vez. Si una puerta de recuperación falla, detener el taller y recuperar salud antes de continuar.

## Infraestructura — 75 min
- 15 min: método de diagnóstico, inventario y contexto.
- T01 (30 min): API inaccesible. MASTER. Localizar fallo usando CRI y journal; recuperar API, tres Ready y controladores. No ejecutar kubeadm reset. Instructor conserva manifiesto original.
- T02 (20 min): WORKER2 deja de informar estado. Diagnosticar por SSH, restaurar agente del nodo y verificar Ready y CRI. No reiniciar todo el clúster.
- 10 min: revisión y cierre. Si no hay autorización, tiempo o acceso SSH, demostración del instructor y registrar NOT RUN.

## Aplicaciones — 150 min
Cada caso usa namespace exclusivo cka-m13-t03 a cka-m13-t07. Desde raíz del repo, crear namespace solo si no existe; aplicar el YAML correspondiente en Ejercicios/CKA-2026/M13 con -n. El instructor puede preaplicar para evitar revelar las causas. No re-aplicar el YAML defectuoso después de reparar.

| Caso | Tiempo | Síntoma y objetivo |
|---|---:|---|
| T03 | 20 min | batch-worker no arranca. Debe estar Ready en kubernetes-worker2 sin modificar etiquetas de nodos. |
| T04 | 25 min | report-web no está disponible. Debe tener APP_MODE=training y readiness HTTP /:80 válida, 1/1 disponible. |
| T05 | 25 min | writer no arranca. Debe usar PVC dinámico local-path 1Gi RWO; escribir marcador T05 y conservarlo tras recrear Pod. |
| T06 | 30 min | catalog no responde al cliente. Restaurar HTTP por nombre desde client; outsider debe seguir bloqueado. No eliminar la política de red. |
| T07 | 30 min | observer no puede listar Pods y audit no responde. Conceder exclusivamente get/list Pods en su namespace; mantener Secrets y delete denegados. Recuperar HTTPRoute y probar HTTP por IP privada/NodePort. |
| Revisión | 20 min | Evidencias, causas, cambios y limpieza. |

T05: nunca eliminar un claim enlazado con datos; solo recrear claim de práctica nunca enlazado tras comprobar estado. T07: si Gateway API o NGF no están instalados, practicar RBAC y registrar routing NOT RUN; no instalar versiones nuevas durante el caso.

## Registro por caso
Síntoma, evidencia inicial, causa raíz, cambio mínimo, resultado funcional, prueba negativa si procede, limpieza y estado PASS/FAIL/NOT RUN. No considerar Running equivalente a Ready. Eliminar únicamente namespace propio tras recoger evidencias; T05 comprobar eliminación del PV dinámico y T07 del dataplane asociado. No borrar CRDs ni controladores compartidos. Cierre obligatorio: tres Ready sin SchedulingDisabled, API readyz, DNS y add-ons presentes sanos. Conservar respaldos protegidos.

Todos los nuevos escenarios son revisados documentalmente, no ensayados como secuencia. Los fallos de infraestructura son supervisados y pueden sustituirse por demostración.
