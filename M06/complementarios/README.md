# M06 — Ejercicios complementarios

[Volver al módulo](../README.md)

Realiza los retos después de explicar los conceptos correspondientes. Desde MASTER, comprueba el contexto, los tres nodos Ready y la salud de Calico y CoreDNS. Cada reto es independiente. Antes de crear un namespace, comprueba que no existe; si existe, detente y consulta al instructor. No modifiques Security Groups, CoreDNS, kube-proxy ni recursos del sistema. No crees balanceadores cloud.

## Preparación común

Para cada reto crea su namespace extra-m06-eNN (sustituye NN por el número del reto) y aplica en él [base.yaml](base.yaml), desde la raíz del repositorio. Espera dos réplicas disponibles de catalog-web y el Pod client Ready. Comprueba que client dispone de wget y nslookup. El Service catalog-web de la base es correcto. No modifiques el archivo original: utiliza copias locales para los nuevos manifiestos.

## E01 — Puerto publicado y puerto real

En extra-m06-e01, crea un segundo Service ClusterIP llamado catalog-alt que seleccione los mismos backends que catalog-web. Debe publicar el puerto 8081 y dirigir el tráfico al puerto del contenedor identificado por el nombre http, no por un número. Verifica las IP virtuales, los EndpointSlices y el acceso HTTP a ambos Services desde client.

**Aceptación:** dos Services con IP virtual distinta, mismos backends Ready y puerto de destino 80; HTTP correcto en ambos puertos publicados.

## E02 — Dos Services, distinta selección

En extra-m06-e02, añade la etiqueta revision=validada a uno solo de los dos Pods de catalog-web (no al Deployment). Crea otro Service ClusterIP llamado catalog-validado, que seleccione únicamente los backends de catalog-web con esa etiqueta, con puerto 80. Compara los EndpointSlices de ambos Services y prueba HTTP desde client. Explica qué sucedería si el Pod etiquetado fuese sustituido.

**Aceptación:** dos endpoints Ready en catalog-web y uno en catalog-validado; ambos responden HTTP. No es necesario eliminar ningún Pod.

## E03 — Un mismo nombre en dos namespaces

Prepara extra-m06-e03 y extra-m06-e03-otro aplicando base.yaml en ambos, con sus respectivos clientes y aplicaciones. Desde client del primer namespace, resuelve el nombre corto catalog-web y el FQDN absoluto del Service del segundo namespace. Desde el segundo cliente realiza la prueba inversa. Comprueba HTTP mediante nombre corto y FQDN (sin punto final para HTTP).

**Aceptación:** cada nombre corto resuelve la ClusterIP del namespace del cliente; cada FQDN identifica la IP del namespace especificado; las peticiones HTTP funcionan.

## E04 — DNS correcto, aplicación inaccesible

En extra-m06-e04, crea un Service ClusterIP llamado catalog-vacio con puerto 80, targetPort 80 y un selector que no coincida con ningún Pod. Desde client comprueba su resolución DNS, su ClusterIP, sus EndpointSlices y el resultado de HTTP con timeout acotado. Corrige exclusivamente el selector para dirigirlo a las dos réplicas de catalog-web y repite las pruebas.

**Aceptación:** demostrar que el nombre puede resolver aunque no haya endpoints utilizables; después, dos endpoints Ready y HTTP correcto sin cambiar la ClusterIP.

## E05 — Acceso por NodePort

En extra-m06-e05, crea un Service NodePort llamado catalog-nodos que seleccione los dos backends, publique el puerto 80 y utilice el puerto real del servidor. Configura externalTrafficPolicy=Cluster y deja que Kubernetes asigne el NodePort. Identifica el puerto asignado y prueba HTTP desde MASTER a las IP privadas de los tres nodos con timeout acotado. A partir de la colocación observada de los Pods, explica qué nodos carecerían de backend local y qué implicaría externalTrafficPolicy=Local. No cambies la política para probarlo.

**Aceptación:** NodePort obtenido dinámicamente, dos endpoints Ready y pruebas HTTP en las tres IP privadas. Si una prueba falla, registra la evidencia y revisa con el instructor la conectividad y kube-proxy; no abras puertos.

## Limpieza de cada reto

Elimina exclusivamente el namespace creado para ese reto (en E03, ambos namespaces), comprueba su desaparición y que los tres nodos y readyz siguen correctos. Elimina solo las copias locales de manifiestos creadas por ti.
