# M13 — Taller de troubleshooting

## Objetivo y normas de trabajo

Resolver incidencias de infraestructura y aplicaciones a partir de síntomas y evidencias. Para cada caso debes identificar la causa raíz, efectuar el cambio mínimo, demostrar recuperación funcional y dejar el clúster en estado saludable.

Trabaja en tu clúster individual, desechable y autorizado, Kubernetes 1.37.4, tres nodos Ready, API, Calico y DNS sanos. MASTER para kubectl; SSH a otro nodo únicamente cuando lo indique el caso. T05 requiere Local Path Provisioner y T07 requiere Gateway API y NGF para routing.

Los casos son independientes. No consultes soluciones durante el intento. El instructor prepara los fallos de infraestructura y supervisa su recuperación. Nunca introduzcas dos fallos de infraestructura simultáneos. Si una puerta de recuperación falla, detén el taller.

## Método común

Antes de cada caso, comprueba el contexto, nodos y API, salvo cuando el propio síntoma impida acceder a ella. Para cada incidencia:

1. Reproduce el síntoma y conserva la salida de error.
2. Identifica el recurso y el componente afectado.
3. Recopila evidencias mediante las herramientas apropiadas.
4. Formula una hipótesis y contrástala antes de cambiar nada.
5. Aplica el cambio mínimo que resuelva la causa, sin ampliar permisos ni sustituir componentes innecesariamente.
6. Repite la prueba inicial y verifica los criterios positivos y negativos indicados.
7. Registra causa, cambio, resultado y limpieza.

## T01 — API de Kubernetes inaccesible

**Nodo:** MASTER. Incidencia preparada por el instructor.

**Síntoma:** kubectl no puede comunicarse con la API del clúster.

1. Reproduce el error mediante una consulta de kubectl. Distingue un error de acceso a la API de un error de autorización o de consulta de un recurso.
2. Comprueba contexto y endpoint configurado. Examina el estado de kubelet y containerd.
3. Utiliza crictl, journalctl y la inspección de los manifiestos estáticos del control plane para localizar la causa. No necesitas una API operativa para estas comprobaciones.
4. Expón la evidencia al instructor y aplica únicamente la corrección autorizada. El instructor conserva el manifiesto original.
5. Comprueba API readyz, acceso kubectl, tres nodos Ready y recuperación de los controladores. No ejecutes kubeadm reset.

**Aceptación:** la API responde, los componentes del sistema están sanos y los tres nodos Ready antes de continuar.

## T02 — WORKER2 deja de informar estado

**Nodo:** WORKER2 por SSH, MASTER para kubectl. Incidencia preparada por el instructor.

1. Desde MASTER identifica el nodo afectado y sus condiciones/eventos. Comprueba que la API y los otros nodos siguen operativos.
2. Conéctate exclusivamente a WORKER2. Confirma su hostname y examina servicios, runtime CRI y logs de kubelet.
3. Identifica el fallo que impide que el nodo informe su estado y presenta las evidencias.
4. Restaura únicamente el componente afectado bajo supervisión. No reinicies todo el clúster.
5. Desde MASTER comprueba WORKER2 Ready, CRI operativo y salud de los componentes del nodo.

**Aceptación:** tres nodos Ready y API sana, sin modificaciones ajenas a la incidencia. Si T01 o T02 no cuentan con autorización o acceso, registra NOT RUN y sigue la demostración del instructor.

## Preparación de T03–T07

Cada caso tiene un namespace exclusivo cka-m13-t03 a cka-m13-t07 y un manifiesto del directorio Ejercicios/CKA-2026/M13.

Antes de cada escenario, verifica que su namespace no existe; créalo y aplica solo el fichero correspondiente con el namespace explícito. El instructor puede preaplicar el escenario para no revelar las causas. No vuelvas a aplicar un YAML defectuoso después de reparar el caso. No consultes otros escenarios durante el intento.

## T03 — Un proceso batch no arranca

**Recurso:** [T03.yaml](M13/T03.yaml), namespace cka-m13-t03.

**Síntoma:** batch-worker no está operativo.

1. Examina el Pod, condiciones, eventos y asignación a nodo.
2. Contrasta los requisitos de colocación del Pod con los nodos disponibles.
3. Identifica la causa y corrige únicamente el recurso de la práctica. Si un campo no es actualizable, crea una copia corregida y recrea solo el Pod.
4. Verifica batch-worker Ready en kubernetes-worker2.

**Restricción:** no modificar etiquetas ni taints de nodos. Registra el estado inicial y final y elimina el namespace.

## T04 — Aplicación web no disponible

**Recurso:** [T04.yaml](M13/T04.yaml), namespace cka-m13-t04.

**Síntoma:** report-web no alcanza disponibilidad.

1. Examina Deployment, ReplicaSet y Pods, eventos y logs. Identifica las referencias de configuración y condiciones de disponibilidad.
2. Investiga y corrige cada problema por separado; verifica el efecto de cada cambio antes de continuar.
3. Comprueba que el contenedor recibe APP_MODE=training.
4. Comprueba una readiness HTTP válida en /, puerto 80. Verifica HTTP directo al Pod desde un cliente autorizado.
5. Comprueba una réplica disponible y ausencia de errores de configuración o de readiness.

Registra las evidencias de las causas y la recuperación. Elimina el namespace.

## T05 — Un escritor no puede utilizar almacenamiento

**Recurso:** [T05.yaml](M13/T05.yaml), namespace cka-m13-t05.

1. Comprueba Local Path Provisioner y StorageClass local-path operativos; si faltan, consulta al instructor antes de comenzar.
2. Examina writer, PVC data, eventos y clases de almacenamiento.
3. Identifica el problema y repara el escenario. El PVC debe utilizar aprovisionamiento dinámico local-path, capacidad solicitada 1Gi y ReadWriteOnce.
4. Nunca elimines un claim enlazado que contenga datos. Solo recrea el PVC exclusivo de esta práctica si confirmas que nunca se ha enlazado, carece de volumeName y no contiene datos.
5. Verifica PVC Bound y writer Ready. Registra PV y nodo.
6. Escribe el marcador T05 en /data/marker.txt. Elimina y recrea exclusivamente writer conservando el claim. Lee el marcador sin reescribirlo.
7. Elimina Pod, PVC y namespace; comprueba la desaparición del PV dinámico. Conserva el provisioner y no borres directorios ajenos.

**Aceptación:** almacenamiento dinámico enlazado y marcador persistente tras recrear el Pod.

## T06 — Un cliente no puede acceder a catalog

**Recurso:** [T06.yaml](M13/T06.yaml), namespace cka-m13-t06.

1. Reproduce desde client el fallo HTTP por nombre catalog. Comprueba también el resultado desde outsider.
2. Examina Pods, Service, EndpointSlices, DNS, puertos y políticas de red. Aísla cada posible causa utilizando pruebas concretas.
3. Aplica la corrección mínima de los recursos de práctica. No elimines la NetworkPolicy ni amplíes el acceso a todos los Pods.
4. Verifica HTTP por nombre desde client. Repite la misma solicitud desde outsider con un timeout acotado: debe seguir bloqueado.
5. Registra las evidencias positivas y negativas y elimina el namespace.

**Aceptación:** catalog responde a client, outsider continúa bloqueado y la política permanece activa.

## T07 — Permisos insuficientes y ruta Audit no disponible

**Recurso:** [T07.yaml](M13/T07.yaml), namespace cka-m13-t07.

### A. Autorización

1. Identifica ServiceAccount observer, Role y RoleBinding asociados.
2. Comprueba los permisos mediante impersonación autorizada usando la identidad system:serviceaccount:cka-m13-t07:observer y sus grupos de ServiceAccount y autenticado.
3. Identifica el problema y concede exclusivamente get/list Pods en ese namespace; no utilices ClusterRoleBinding ni permisos globales.
4. Verifica autorización get/list Pods, consulta real de Pods permitida, delete pods y get/list secrets denegados, y ausencia de acceso concedido a otros namespaces. No imprimas Secrets.

### B. Routing

Si Gateway API o NGF no están instalados, aplica únicamente los documentos del manifiesto correspondientes a RBAC, realiza A y registra routing NOT RUN. No instales versiones nuevas durante este caso.

1. Identifica Deployment y Service audit, Gateway audit-gateway, HTTPRoute audit y dataplane.
2. Comprueba Gateway Programmed y las condiciones de la ruta; identifica el hostname y ruta declarados.
3. Desde MASTER, reproduce el fallo HTTP mediante IP privada y NodePort del dataplane, utilizando la cabecera Host requerida.
4. Examina las referencias de backend, Services y EndpointSlices. Corrige exclusivamente los campos incorrectos.
5. Comprueba condiciones Accepted/ResolvedRefs actuales y HTTP correcto usando la misma prueba.

**Aceptación:** observer puede consultar Pods con privilegio mínimo y el acceso HTTP a Audit funciona. Elimina el namespace y verifica desaparición del dataplane asociado; conserva los CRDs y NGF.

## Registro de evidencias y cierre

Completa una ficha por caso:

| Campo | Resultado |
| --- | --- |
| Caso y namespace/nodo | |
| Síntoma y prueba inicial | |
| Evidencia | |
| Causa raíz | |
| Cambio mínimo | |
| Prueba funcional posterior | |
| Prueba negativa, si procede | |
| Limpieza | |
| Estado PASS / FAIL / NOT RUN | |

No consideres Running equivalente a Ready. Comprueba al terminar tres nodos Ready sin SchedulingDisabled, API readyz, DNS y add-ons presentes sanos. Conserva respaldos protegidos y no elimines controladores ni recursos compartidos.

Los escenarios se han revisado documentalmente; los resultados deben obtenerse en tu clúster. Los fallos de infraestructura solo se realizan bajo supervisión.
