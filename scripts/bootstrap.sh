#!/usr/bin/env bash
# Usage: ENV=dev ./scripts/bootstrap.sh   (after terraform apply)
set -euo pipefail
ENV="${ENV:-dev}"
TF_DIR="infra/terraform"
RG=$(terraform -chdir=$TF_DIR output -raw resource_group)
AKS=$(terraform -chdir=$TF_DIR output -raw cluster_name)
AMW=$(terraform -chdir=$TF_DIR output -raw monitor_workspace_id)
GRAF=$(terraform -chdir=$TF_DIR output -raw grafana_id)
ARGOCD_VERSION="${ARGOCD_VERSION:-stable}"   # PIN a real version (e.g. v2.x.y) in prod

echo ">> kubeconfig"
az aks get-credentials -g "$RG" -n "$AKS" --overwrite-existing
kubelogin convert-kubeconfig -l azurecli

echo ">> link Managed Prometheus + Grafana"
az aks update -g "$RG" -n "$AKS" --enable-azure-monitor-metrics \
  --azure-monitor-workspace-resource-id "$AMW" --grafana-resource-id "$GRAF" || true

echo ">> Argo CD"
kubectl create ns argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply --server-side -n argocd \
  -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"
kubectl -n argocd rollout status deploy/argocd-server --timeout=300s

echo ">> root app (edit repoURL first!)"
kubectl apply -f gitops/argocd/root-app.yaml
echo "Initial admin password:"
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
