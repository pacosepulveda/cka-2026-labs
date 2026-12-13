# Kustomize — base y overlays

Validado el 12-12-2026 con kubectl 1.36.8 y Kustomize integrado 5.8.1. No instalar otro binario.

Objetivo: generar dos variantes de la misma aplicación sin duplicar el Deployment. Desarrollo usa una réplica y producción dos. Los namespaces representan entornos docentes, no una arquitectura de producción.

Desde esta carpeta:

```bash
kubectl version --client
kubectl kustomize overlays/dev
kubectl kustomize overlays/prod
kubectl create namespace cka-kustomize-dev
kubectl create namespace cka-kustomize-prod
kubectl apply -k overlays/dev
kubectl apply -k overlays/prod
kubectl -n cka-kustomize-dev rollout status deployment/web --timeout=120s
kubectl -n cka-kustomize-prod rollout status deployment/web --timeout=120s
kubectl get deployments -n cka-kustomize-dev
kubectl get deployments -n cka-kustomize-prod
```

Esperado: 1/1 y 2/2 réplicas Ready, respectivamente. Inspeccionar namespace y replicas en los manifiestos renderizados.

Preguntas: ¿qué cambios se aplican sin modificar base? ¿Qué diferencias hay entre kubectl kustomize y kubectl apply -k? ¿Cómo se añadiría una variante para staging?

Limpieza (solo namespaces de este ejercicio):

```bash
kubectl delete namespace cka-kustomize-dev cka-kustomize-prod
```
