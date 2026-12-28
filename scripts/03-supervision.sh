#!/usr/bin/env bash
# Prometheus + Grafana (chapitre 5). Minikube doit être démarré.
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)"
MINIKUBE_IP="$(minikube ip)"
sed "s|MINIKUBE_IP|$MINIKUBE_IP|g" "$DIR/monitoring/prometheus.yml" > "$HOME/prometheus.yml"
chmod 644 "$HOME/prometheus.yml"

docker rm -f prometheus 2>/dev/null || true
# --network host : Prometheus atteint à la fois Jenkins (localhost) et le réseau de minikube
docker run -d --name prometheus --restart unless-stopped --network host \
  -v "$HOME/prometheus.yml:/etc/prometheus/prometheus.yml:ro" prom/prometheus

docker start grafana 2>/dev/null || \
  docker run -d --name grafana --restart unless-stopped -p 3000:3000 \
    -v grafana_data:/var/lib/grafana grafana/grafana
