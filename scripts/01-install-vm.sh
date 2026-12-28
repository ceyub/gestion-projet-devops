#!/usr/bin/env bash
# Installation des outils sur la VM Ubuntu (Vagrant). À lancer avec l'utilisateur vagrant.
set -euo pipefail

sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg git maven fontconfig openjdk-21-jdk

# --- Docker (chapitre 3) ---
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo $VERSION_CODENAME) stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin

# --- Node.js 24 (Angular 22) ---
curl -fsSL https://deb.nodesource.com/setup_24.x | sudo -E bash -
sudo apt-get install -y nodejs

# --- Jenkins LTS (chapitre 2) ---
sudo curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key -o /etc/apt/keyrings/jenkins-keyring.asc
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
  | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo apt-get update
sudo apt-get install -y jenkins

# Jenkins et vagrant peuvent utiliser Docker sans sudo
sudo usermod -aG docker jenkins
sudo usermod -aG docker "$USER"
sudo systemctl enable --now docker jenkins
sudo systemctl restart jenkins

# --- kubectl et minikube (chapitre 6) ---
curl -fsSLO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl && rm kubectl
curl -fsSLO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube && rm minikube-linux-amd64

echo "Mot de passe initial Jenkins :"
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
echo "Déconnectez-vous puis reconnectez-vous (exit ; vagrant ssh) pour activer le groupe docker."
