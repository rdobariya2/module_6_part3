#!/usr/bin/env bash
# apply_minikube_dockerenv.sh - build the images inside minikube and deploy.
# Run from the project folder (the one with backend/, transactions/,
# studentportfolio/ and k8s/ in it):  ./apply_minikube_dockerenv.sh
# The images are built with the same ghcr.io names the deployments use,
# so the pods pick them up without pulling from the registry.

set -euo pipefail
cd "$(dirname "$0")"

command -v minikube >/dev/null 2>&1 || { echo "[ERROR] minikube is not installed."; exit 1; }
command -v kubectl >/dev/null 2>&1 || { echo "[ERROR] kubectl is not installed."; exit 1; }
command -v docker >/dev/null 2>&1 || { echo "[ERROR] Docker is not installed."; exit 1; }
docker info >/dev/null 2>&1 || { echo "[ERROR] Docker is not running. Start Docker Desktop and try again."; exit 1; }

for d in backend transactions studentportfolio syncer k8s; do
  [ -d "$d" ] || { echo "[ERROR] Folder $d not found. Run this script from the project folder."; exit 1; }
done

echo "[INFO] Starting minikube (Docker driver)."
minikube start --driver=docker
minikube status

echo "[INFO] Enabling the metrics-server addon (for the HPAs)."
minikube addons enable metrics-server || true

# Force builds into minikube's Docker daemon (Docker driver)
eval "$(minikube -p minikube docker-env)"

OWNER="rdobariya2"
REPO="module_6_part3"
for svc in backend transactions studentportfolio syncer; do
  tag="ghcr.io/${OWNER}/${REPO}-${svc}:latest"
  echo ">> docker build -t ${tag} ./${svc}"
  docker build -t "${tag}" "./${svc}"
done

echo "==> Verify images inside the node's Docker:"
minikube ssh -- docker images | grep -E 'module_6_part3' || true

echo "==> Apply manifests"
kubectl apply -f k8s/

echo "==> Restart deployments to pick up local images"
kubectl rollout restart deploy backend transactions studentportfolio transactions-sync

echo
echo "==> Waiting for all pods to be ready"
kubectl get pods
echo
echo "Open the app:"
echo "  minikube service nginx"
echo "or http://$(minikube ip):30080"
