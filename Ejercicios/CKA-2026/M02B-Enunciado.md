# P02-B — Diagnóstico del API Server (opcional, 15 min)

**Objetivo:** recuperar un API Server que no arranca usando diagnóstico local. **Nodo:** MASTER exclusivamente. **Prerrequisitos:** clúster desechable del alumno, tres Ready, readyz OK, SSH y autorización del instructor. No realizar si falta tiempo o el clúster no está sano: se retomará en M13.

El instructor prepara un único argumento inválido en el manifiesto estático del API Server, conservando el original fuera de /etc/kubernetes/manifests. Identifica el error mediante crictl y journalctl, explica por qué kubectl puede fallar y recupera el manifiesto autorizado.

**Validación:** API readyz OK, tres Ready, static Pods recuperados y diff sin cambios respecto al original.

**Limpieza:** conservar respaldo protegido fuera del directorio observado por kubelet. No tocar etcd, no resetear el clúster. Si no se recupera, detener la práctica y avisar al instructor.

**Estado:** adaptación de Ejercicios/Modulo2; inyección concreta no ensayada en P01.
