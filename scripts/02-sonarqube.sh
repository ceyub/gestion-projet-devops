#!/usr/bin/env bash
# SonarQube (chapitre 4). Relancer le script redémarre le même conteneur.
set -euo pipefail
sudo sysctl -w vm.max_map_count=524288
echo "vm.max_map_count=524288" | sudo tee /etc/sysctl.d/99-sonarqube.conf > /dev/null
docker start sonarqube 2>/dev/null || \
  docker run -d --name sonarqube --restart unless-stopped -p 9000:9000 \
    -v sonar_data:/opt/sonarqube/data sonarqube:community
