# M07 — Almacenamiento y configuración (120 min con teoría)

**Prerrequisitos:** tres nodos Ready, API y Calico operativos, ejercicios anteriores limpios. MASTER para kubectl desde raíz del repositorio; WORKER1 exclusivamente para preparar y limpiar el directorio de P07-B. Imágenes nginx:1.28-alpine y busybox:1.36. Comprobar que namespaces y recursos cluster-scoped de esta práctica no existen; detenerse si existen. No usar datos sensibles reales ni crear recursos AWS.

## P07-A — ConfigMap, Secret y emptyDir (25 min)

1. Crear namespace cka-m07-a y aplicar M07-config.yaml. El Pod tiene dos referencias obligatorias a claves ausentes. Consultar eventos y describe de Pod, ConfigMap y Secret; no volcar datos del Secret.
2. Corregir la clave requerida del ConfigMap con valor mode=training. Esperar que desaparezca el error de montaje; localizar el error de configuración del contenedor. Corregir la clave token del Secret usando exclusivamente demo-only.
3. Esperar Ready. Comprobar APP_MODE=training, contenido de application.properties y presencia de DEMO_TOKEN sin imprimir su valor.
4. Cambiar MODE y application.properties a production. Observar actualización eventual del archivo montado y que APP_MODE no cambia hasta recrear el Pod. Si la actualización proyectada tarda, registrar espera y observar antes de continuar.
5. Aplicar M07-emptydir.yaml. Escribir un marcador desde writer y leerlo desde reader. Eliminar únicamente shared-data, recrearlo, esperar Ready y demostrar que el archivo ya no existe.
6. Eliminar cka-m07-a y verificar desaparición.

## P07-B — PV local estático y Retain (25 min)

1. **WORKER1:** confirmar hostname kubernetes-worker1 y que /mnt/cka-m07-local no existe; crear directorio exclusivo mediante sudo install -d -m 0755 -o root -g root /mnt/cka-m07-local. Si existe, detenerse. BusyBox del laboratorio ejecuta como root; no usar chmod 777.
2. **MASTER:** verificar ausencia de PV cka-m07-local y StorageClass cka-m07-static, crear namespace cka-m07-b, aplicar M07-static-volume.yaml, M07-static-claim.yaml y M07-static-pod.yaml.
3. Diagnosticar por qué el PVC permanece Pending y el Pod no se planifica. Distinguir clase inexistente de WaitForFirstConsumer. Comparar PV, PVC, SC y eventos.
4. Confirmar que el PVC nunca se ha enlazado, que no tiene volumeName y que no contiene datos. Eliminar el Pod consumidor, eliminar únicamente ese PVC y recrearlo con clase cka-m07-static. No intentar modificar storageClassName de un PVC existente. Recrear el Pod.
5. Verificar Bound, worker1 y afinidad del PV. Escribir marcador único CKA-M07-STATIC en /data/marker.txt; leerlo también desde WORKER1. Eliminar y recrear exclusivamente el Pod con mismo claim; comprobar marcador sin reescribirlo.
6. Eliminar Pod y PVC, observar PV Released (Retain); comprobar que el marcador sigue en WORKER1. Eliminar PV, StorageClass y namespace de práctica. WORKER1: borrar solo marker.txt y usar rmdir sobre el directorio exclusivo vacío. Si hay archivos adicionales, detenerse e inspeccionar; no usar rm -rf.

## P07-C — Aprovisionamiento dinámico (30 min)

### Preparación controlada (MASTER)
Local Path Provisioner v0.0.38, no default, WaitForFirstConsumer, Delete. Si ya existe, comprobar versión, StorageClass y salud antes de reutilizar. Si no está instalado, verificar que no hay instalación parcial ni SC homónima, descargar el manifiesto fijado, verificar SHA256 observado en P01 y aplicar.

```bash
D=$(mktemp -d)
curl -fL --retry 3 https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.38/deploy/local-path-storage.yaml -o "$D/local-path-storage.yaml"
echo "85003e103b1582ec3e745ed89b3f6d9f92b669c8cab5324b9016014200d23fe8  $D/local-path-storage.yaml" | sha256sum -c -
```

Si checksum falla, detenerse: no aplicar ni sustituir por latest. Revisar manifiesto y aplicar solo tras PASS.

```bash
kubectl apply -f "$D/local-path-storage.yaml"
kubectl -n local-path-storage rollout status deployment/local-path-provisioner --timeout=180s
kubectl get sc local-path -o yaml
kubectl -n local-path-storage get deployment local-path-provisioner -o jsonpath='{.spec.template.spec.containers[*].image}'
```

Esperado: provisioner rancher.io/local-path, WaitForFirstConsumer, Delete, sin default. Si el manifiesto original difiere de lo observado, detenerse y revisar con instructor. No cambiar una clase compartida ni instalar otra versión.

### Tareas
1. Crear namespace cka-m07-c y aplicar M07-dynamic-claim.yaml sin Pod. Observar Pending esperado.
2. Aplicar M07-dynamic-pod.yaml, esperar Ready, verificar PVC Bound, PV creado, RWO, afinidad y tipo de backend. Registrar nombre del PV y nodo.
3. Escribir marcador CKA-M07-DYNAMIC; eliminar y recrear solo el Pod, esperar Ready y comprobar marcador sin reescribir.
4. Eliminar Pod y PVC, esperar desaparición del PV dinámico y comprobar limpieza del backend con el instructor en el nodo registrado. No tocar directorios de otros claims. Eliminar namespace.
5. Mantener el provisioner y la StorageClass local-path para próximos módulos.

**Aceptación:** configuración efectiva y Secret no divulgado; emptyDir desaparece al recrear Pod; PV estático Bound y persistente en worker1, Retain conserva datos; PVC dinámico pasa Pending→Bound, persistencia y Delete comprobados. Tres nodos Ready y API sana al cerrar.

**Límites:** almacenamiento local no replicado, sin HA ni cuota efectiva de 1Gi, local-path no es CSI. P01 validó el flujo dinámico básico; estas secuencias exactas y el escenario estático no se han ensayado. No declarar PASS sin resultados reales.
