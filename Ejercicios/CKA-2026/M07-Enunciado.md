# M07 — Almacenamiento y configuración

## Objetivos y preparación

Configurar una aplicación con ConfigMaps y Secrets, distinguir volúmenes efímeros y persistentes, y comprobar el aprovisionamiento estático y dinámico.

Trabaja desde MASTER, raíz del repositorio, excepto las operaciones expresamente indicadas en WORKER1. Comprueba los tres nodos Ready, API y Calico operativos, prácticas anteriores limpias y acceso a nginx:1.28-alpine y busybox:1.36. Verifica ausencia de los namespaces y recursos globales de esta práctica antes de crearlos; si existen, detente y consulta. No utilices secretos reales ni recursos AWS adicionales.

## P07-A — ConfigMap, Secret y emptyDir

### A.1. Diagnosticar las referencias de configuración

1. Crea cka-m07-a y aplica [M07-config.yaml](M07-config.yaml).
2. Identifica el Pod reporting-web, ConfigMap reporting-config y Secret reporting-secret.
3. Inspecciona los eventos y la descripción del Pod. Compara los nombres de las claves solicitadas por el Pod con las existentes en los objetos. No imprimas el contenido del Secret; consulta únicamente nombres de claves.
4. Corrige el ConfigMap de modo que incluya la clave requerida para el fichero application.properties, con contenido mode=training. Conserva MODE=training.
5. Comprueba que desaparece el error de montaje y localiza el error de configuración relacionado con el Secret.
6. Añade la clave token al Secret utilizando exclusivamente el valor ficticio demo-only. No muestres el valor al verificarlo.
7. Comprueba que reporting-web está Ready.

### A.2. Comparar variables y archivos proyectados

1. Ejecuta un comando dentro del contenedor web para comprobar APP_MODE=training.
2. Lee /etc/reporting/application.properties y comprueba mode=training. Verifica que DEMO_TOKEN existe sin imprimirlo.
3. Modifica el ConfigMap: MODE debe valer production y application.properties debe contener mode=production.
4. Consulta el fichero montado y comprueba su actualización eventual. Repite la consulta si aún no se ha propagado.
5. Comprueba APP_MODE en el mismo contenedor. Anota si ha cambiado.
6. Elimina exclusivamente reporting-web y recréalo a partir de una copia de la definición original que contenga solo el Pod, sin volver a aplicar el ConfigMap o Secret iniciales. Comprueba APP_MODE=production y el fichero actualizado.
7. Explica la diferencia entre inyectar una variable de entorno y proyectar un ConfigMap como volumen.

### A.3. Comprobar un volumen efímero

1. Aplica [M07-emptydir.yaml](M07-emptydir.yaml) en cka-m07-a y comprueba shared-data Ready.
2. Identifica los contenedores writer y reader y sus rutas de montaje del volumen compartido.
3. Crea desde writer el archivo /data/marker.txt con el texto CKA-M07-EMPTYDIR. Lee el mismo archivo desde reader bajo /cache.
4. Elimina únicamente shared-data y vuelve a aplicar el manifiesto emptyDir. Comprueba que el Pod nuevo está Ready y que el marcador anterior ya no existe.
5. Explica qué diferencia existe entre reiniciar un contenedor y eliminar el Pod que contiene emptyDir.
6. Elimina cka-m07-a y verifica su desaparición.

## P07-B — PV local estático y política Retain

### B.1. Preparar el almacenamiento (WORKER1)

1. Conéctate por SSH exclusivamente a kubernetes-worker1 y verifica el hostname.
2. Comprueba que /mnt/cka-m07-local no existe. Si existe, no lo reutilices.
3. Crea el directorio exclusivo mediante sudo install -d -m 0755 -o root -g root /mnt/cka-m07-local. Los contenedores BusyBox del escenario ejecutan como root; no utilices chmod 777.

### B.2. Diagnosticar el enlace

1. Regresa a MASTER. Verifica ausencia de PV cka-m07-local, StorageClass cka-m07-static y namespace cka-m07-b.
2. Crea cka-m07-b. Aplica [M07-static-volume.yaml](M07-static-volume.yaml), [M07-static-claim.yaml](M07-static-claim.yaml) y [M07-static-pod.yaml](M07-static-pod.yaml), especificando el namespace para los recursos namespaced.
3. Consulta PV, PVC reporting-data, Pod reporting-local y StorageClass. El PVC permanece Pending y el Pod no se planifica.
4. Compara storageClassName, capacidad, modos de acceso, volumeBindingMode, afinidad del PV y eventos. Distingue clase inexistente de WaitForFirstConsumer.
5. Confirma que el PVC nunca ha estado enlazado, carece de volumeName y no contiene datos. Elimina el Pod consumidor y exclusivamente ese PVC. Recrea el claim con clase cka-m07-static mediante copia corregida del manifiesto. No intentes modificar storageClassName de un PVC existente. Recrea el Pod.
6. Comprueba PVC y PV Bound, Pod Ready en WORKER1 y afinidad del PV.

### B.3. Comprobar persistencia y Retain

1. Escribe CKA-M07-STATIC en /data/marker.txt desde reporting-local.
2. En WORKER1, lee /mnt/cka-m07-local/marker.txt y compara el contenido.
3. Desde MASTER, elimina solo el Pod consumidor y recréalo conservando el PVC. Comprueba el marcador sin reescribirlo.
4. Elimina el Pod y después el PVC. Observa PV Released y verifica en WORKER1 que el marcador sigue existiendo.
5. Desde MASTER, elimina exclusivamente PV cka-m07-local, StorageClass cka-m07-static y namespace cka-m07-b.
6. En WORKER1, borra solo marker.txt y usa rmdir sobre el directorio exclusivo vacío. Si hay archivos adicionales, detente e inspecciona; no uses rm -rf.

## P07-C — Aprovisionamiento dinámico

### C.1. Preparación controlada (MASTER)

Local Path Provisioner v0.0.38, no default, WaitForFirstConsumer, Delete. Si ya existe, verifica versión, StorageClass y salud antes de reutilizarlo. Si no está instalado, comprueba ausencia de instalación parcial y SC homónima, descarga el manifiesto fijado y verifica el checksum de referencia.

```bash
D=$(mktemp -d)
curl -fL --retry 3 https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.38/deploy/local-path-storage.yaml -o "$D/local-path-storage.yaml"
echo "85003e103b1582ec3e745ed89b3f6d9f92b669c8cab5324b9016014200d23fe8  $D/local-path-storage.yaml" | sha256sum -c -
```

Si falla el checksum, detente. Revisa el manifiesto antes de aplicarlo y no sustituyas la versión por latest.

```bash
kubectl apply -f "$D/local-path-storage.yaml"
kubectl -n local-path-storage rollout status deployment/local-path-provisioner --timeout=180s
kubectl get sc local-path -o yaml
kubectl -n local-path-storage get deployment local-path-provisioner -o jsonpath='{.spec.template.spec.containers[*].image}'
```

Verifica rancher.io/local-path, WaitForFirstConsumer, Delete y ausencia de marca default. Si difiere, consulta al instructor; no cambies una clase compartida.

### C.2. Crear un volumen bajo demanda

1. Crea cka-m07-c y aplica solo [M07-dynamic-claim.yaml](M07-dynamic-claim.yaml). Consulta el PVC reporting-data y sus eventos; Pending es esperado sin consumidor.
2. Aplica [M07-dynamic-pod.yaml](M07-dynamic-pod.yaml). Comprueba reporting-dynamic Ready y PVC Bound.
3. Identifica el PV generado automáticamente, su nombre, capacidad, RWO, StorageClass, reclaimPolicy, backend y nodo asociado. Registra el nombre del PV y el nodo.
4. Escribe CKA-M07-DYNAMIC en /data/marker.txt. Elimina solo el Pod y recréalo con el mismo claim. Comprueba que sigue existiendo el marcador.
5. Explica qué diferencia este aprovisionamiento del estático.

### C.3. Comprobar Delete y limpiar

1. Elimina el Pod y después el PVC. Comprueba que desaparece el PV dinámico y verifica con el instructor la limpieza del backend en el nodo registrado. No borres directorios ajenos.
2. Elimina cka-m07-c. Conserva el provisioner y la StorageClass local-path para próximos módulos.

## Criterios de finalización

| Apartado | Evidencia |
| --- | --- |
| A | Configuración efectiva, Secret no divulgado, actualización de fichero frente a variable, emptyDir eliminado con el Pod |
| B | PV/PVC Bound, persistencia en WORKER1 y conservación de datos con Retain |
| C | PVC Pending→Bound, PV generado, persistencia y eliminación con Delete |
| Cierre | Namespaces y recursos exclusivos eliminados; API sana, tres nodos Ready |

El almacenamiento local no proporciona replicación, HA ni cuota efectiva de 1Gi; local-path no es CSI. Registra los resultados reales de tu ejecución.
