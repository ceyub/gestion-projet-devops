#!/usr/bin/env bash
# Usage : bash k8s/deploy.sh <login_dockerhub> [tag]
set -euo pipefail
USER_HUB="${1:?login DockerHub manquant}"
TAG="${2:-latest}"
DIR="$(cd "$(dirname "$0")" && pwd)"

# L'ordre compte : namespace, configuration, base de données, puis applications
for f in namespace mysql-secret app-config mysql-pvc mysql-deployment mysql-service \
         backend-deployment backend-service frontend-deployment frontend-service; do
  sed -e "s|DOCKERHUB_USER|$USER_HUB|g" -e "s|IMAGE_TAG|$TAG|g" "$DIR/$f.yaml" | kubectl apply -f -
done

kubectl -n gestion rollout status deployment/mysql    --timeout=300s
kubectl -n gestion rollout status deployment/backend  --timeout=360s
kubectl -n gestion rollout status deployment/frontend --timeout=180s
kubectl -n gestion get pods,svc
