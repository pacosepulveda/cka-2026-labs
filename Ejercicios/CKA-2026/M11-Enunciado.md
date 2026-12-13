# M11 — RBAC y NetworkPolicy (60 min con teoría)

MASTER, raíz del repositorio. Requisitos: tres nodos Ready, Calico y CoreDNS sanos, prácticas anteriores limpias. Verificar ausencia de namespaces rbac-test y netpol-demo; si existen, detenerse. No modificar RBAC ni políticas del sistema. Solo datos ficticios.

## P11-A — Mínimo privilegio (15 min)
1. Aplicar M11-rbac.yaml. Identificar ServiceAccount rbac-student, Role workload-reader, RoleBinding y Secret de demostración. Esperar Deployment nginx Ready.
2. Como administrador autorizado a impersonar, usar kubectl auth can-i con identidad system:serviceaccount:rbac-test:rbac-student y grupos system:serviceaccounts, system:serviceaccounts:rbac-test, system:authenticated. Comprobar list pods y deployments en rbac-test (yes), delete pods y get secrets en rbac-test (no), list pods en kube-system (no).
3. Confirmar mediante get pods permitido y get secret demo-secret denegado (Forbidden). No imprimir valores ni generar tokens. Si hay permisos inesperados, investigar bindings; no eliminarlos a ciegas.
4. Eliminar únicamente rbac-test creado en esta práctica.

## P11-B — NetworkPolicy con Calico (25 min)
1. Aplicar M11-netpol-workloads.yaml y esperar client, frontend y backend Ready. Comprobar wget y HTTP 200 con contenido frontend OK/backend OK. Registrar matriz de tres conexiones: client→frontend, client→backend, frontend→backend.
2. Aplicar M11-netpol-default-deny.yaml. Repetir las tres conexiones con timeout acotado: todas deben fallar. Comprobar DNS y endpoints si hay dudas.
3. Aplicar M11-netpol-allow-client-frontend.yaml: solo client→frontend permitido.
4. Aplicar M11-netpol-allow-frontend-backend.yaml: client→frontend y frontend→backend permitidos; client→backend denegado. Explicar que el frontend de prueba no actúa como proxy; las conexiones se originan mediante exec.
5. Revocar únicamente allow-frontend-to-backend y comprobar que el flujo deja de funcionar; reaplicar y verificar recuperación.
6. Opcional si hay tiempo: aplicar M11-netpol-client-egress.yaml. El cliente queda aislado en salida, excepto hacia frontend TCP 8080. Probar acceso por IP directa del Pod frontend y resolución DNS absoluta de kubernetes.default.svc.cluster.local. Aplicar M11-netpol-allow-dns-egress-opcional.yaml para recuperar DNS y verificar HTTP por Service. Esta última política selecciona todos los Pods y también aísla su salida; para conservar frontend→backend durante la ampliación, limitarla a role=client mediante copia revisada antes de aplicar. Si falla DNS por particularidades de NAT/CNI, registrar e investigar sin ampliar permisos indiscriminadamente.
7. Eliminar namespace netpol-demo y verificar API y nodos.

**Aceptación:** matriz RBAC exacta, Forbidden real, matriz de red positiva/negativa y revocación verificadas. Egress opcional se registra separadamente. P01 validó deny/allow/revocación en escenario equivalente, no estos manifiestos completos ni egress DNS. No declarar PASS sin resultados reales.
