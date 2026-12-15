# M07 — Ejercicios complementarios

[Volver al módulo](../README.md)

Realiza solo los retos indicados por el instructor después de explicar los conceptos correspondientes. Trabaja desde MASTER, en la raíz del repositorio, con tres nodos Ready. Cada reto es independiente. Comprueba que su namespace no existe antes de crearlo; si existe, detente. Utiliza copias locales de los manifiestos de referencia y no los modifiques en el repositorio. Usa únicamente datos ficticios. No crees recursos AWS ni modifiques StorageClasses compartidas.

## E01 — Una configuración, dos consumidores

En extra-m07-e01 prepara una copia de Ejercicios/CKA-2026/M07-config.yaml. Adapta el ConfigMap para que contenga MODE=validation y application.properties con mode=validation; el Secret debe proporcionar la clave token con un valor ficticio. Añade un segundo Pod a partir de la definición del primero, con nombre distinto, que consuma los mismos recursos. Comprueba que ambos Pods alcanzan Ready y reciben la configuración. Cambia MODE y el archivo a audit; observa la actualización eventual del archivo y compara las variables de entorno. Recrea solo el segundo Pod usando una copia actualizada del manifiesto del Pod (sin reaplicar los valores antiguos del ConfigMap ni del Secret).

**Aceptación:** ambos archivos muestran audit; el primer Pod conserva APP_MODE=validation y el segundo recibe APP_MODE=audit. Verifica la presencia del token sin imprimirlo.

**Limpieza:** elimina exclusivamente extra-m07-e01 y tus copias locales.

## E02 — Una referencia a Secret incorrecta

En extra-m07-e02 prepara una copia de Ejercicios/CKA-2026/M07-config.yaml con el ConfigMap completo (MODE=training y application.properties con mode=training), pero conserva la clave incorrecta del Secret. Aplica la copia. Identifica mediante estados, describe y eventos por qué no arranca el contenedor. Corrige exclusivamente el Secret con un token ficticio, sin cambiar el Pod ni divulgar el valor. Comprueba que el mismo Pod alcanza Ready.

**Aceptación:** evidencia del error de referencia, UID del Pod sin cambios, configuración efectiva y token presente sin mostrar su contenido.

**Limpieza:** elimina exclusivamente extra-m07-e02 y tu copia local.

## E03 — Compartir datos temporales

En extra-m07-e03 prepara una copia de Ejercicios/CKA-2026/M07-emptydir.yaml. Cambia el punto de montaje del contenedor reader a /incoming y conserva el mismo volumen compartido. Escribe dos marcadores distintos desde writer en /data y comprueba su lectura desde reader. Escribe un tercer marcador desde reader y comprueba que writer lo observa. Elimina y recrea el Pod a partir de tu copia.

**Aceptación:** comunicación bidireccional por archivos, tres marcadores visibles desde ambos contenedores antes de recrear el Pod y ausentes después. Explica por qué los puntos de montaje pueden diferir.

**Limpieza:** elimina exclusivamente extra-m07-e03 y tu copia local.

## E04 — Compatibilidad entre PV y PVC

En este reto no se crean recursos. Analiza copias de Ejercicios/CKA-2026/M07-static-volume.yaml y M07-static-claim.yaml. Identifica el tamaño, access mode, clase, política de recuperación, modo de binding, afinidad y reserva del PV. Para un PVC del namespace reservado que solicita el mismo nombre de claim, determina si cada alternativa podría enlazarse a ese PV: (a) 1Gi, ReadWriteOnce, cka-m07-static; (b) 2Gi, ReadWriteOnce, cka-m07-static; (c) 1Gi, ReadWriteMany, cka-m07-static; (d) 1Gi, ReadWriteOnce, cka-m07-wrong. Supón que el PV está disponible, los demás atributos son compatibles y no hay otros PV ni provisioners que satisfagan la petición. Explica también qué sucede con los datos si se elimina el PVC enlazado y la política es Retain.

**Aceptación:** justificar cada caso con los campos del manifiesto y distinguir compatibilidad de binding efectivo con WaitForFirstConsumer. No apliques los manifiestos.

## E05 — Dos Pods sucesivos, un mismo almacenamiento

Solo después de P07-C, verifica que local-path está operativo, con WaitForFirstConsumer y Delete. En extra-m07-e05 aplica Ejercicios/CKA-2026/M07-dynamic-claim.yaml. Registra el estado inicial del PVC sin consumidor. Aplica M07-dynamic-pod.yaml, espera Ready y registra el PV, nodo y afinidad. Escribe un marcador ficticio en /data/marker.txt. Elimina únicamente el Pod. Prepara una copia del manifiesto del Pod con un nombre diferente, conservando el claim, y aplícala. Comprueba que lee el marcador sin reescribirlo y que utiliza el mismo PV. Elimina el segundo Pod y el PVC y comprueba la desaparición del PV.

**Aceptación:** Pending inicial esperado, Bound tras consumidor, persistencia entre Pods con nombres distintos, mismo PV y limpieza con Delete. Explica por qué esto no demuestra replicación ni alta disponibilidad.

**Limpieza:** elimina exclusivamente extra-m07-e05 y tu copia local. Conserva local-path y su provisioner.
