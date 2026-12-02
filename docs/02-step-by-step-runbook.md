# Step-by-step runbook

## 0. Tools
az (>=2.60), terraform (>=1.7), kubectl, kubelogin, kustomize, istioctl (matching your revision), git, gh, optional: k6, conftest.

## 1. Push to GitHub
```bash
cd aks-istio-platform
git init -b main && git add . && git commit -m "feat: initial AKS Istio platform"
gh repo create saidevops32/aks-istio-platform --private --source=. --push
```
Then replace `saidevops32` in `gitops/argocd/**` and `.github/CODEOWNERS`; protect `main` (PR + review + required checks).

## 2. Azure login + remote state (once)
```bash
az login && az account set --subscription <SUB_ID>
export TF_VAR_subscription_id=<SUB_ID>
az group create -n rg-tfstate -l centralindia
az storage account create -n sttfstate<unique> -g rg-tfstate -l centralindia --sku Standard_LRS --allow-blob-public-access false
az storage container create --account-name sttfstate<unique> -n tfstate --auth-mode login
cp infra/terraform/backend.tf.example infra/terraform/backend.tf   # edit names
```

## 3. Pick the Istio revision (do not guess)
```bash
./scripts/get-istio-revision.sh centralindia
```
Put the chosen revision (e.g. `asm-1-30`) in **three places**: `infra/terraform/envs/dev.tfvars`, `platform/mesh/meshconfig.yaml` (ConfigMap name `istio-shared-configmap-<rev>`), `apps/bookinfo/base/namespace.yaml` (`istio.io/rev`). Also set `admin_group_object_ids`.

## 4. Provision
```bash
make validate
make plan ENV=dev && make apply ENV=dev
```
Creates VNet, AKS (Istio add-on + external ingress gateway), ACR, Log Analytics, Managed Prometheus, Grafana.

## 5. (Recommended) mirror images into ACR
```bash
./scripts/acr-import-images.sh $(terraform -chdir=infra/terraform output -raw acr_name)
```
Uncomment the `images:` block in `apps/bookinfo/overlays/dev/kustomization.yaml`, commit.

## 6. Bootstrap GitOps
```bash
ENV=dev make bootstrap       # kubeconfig, Prometheus link, Argo CD, root app
kubectl get applications -n argocd -w
```

## 7. Verify
```bash
export RG=rg-mesh-dev AKS=aks-mesh-dev
make verify
```
Expect: pods 2/2, HTTP 200 on /productpage, plaintext from non-mesh namespace rejected, unauthorized call denied.

## 8. Canary (GitOps way)
Edit weights in `apps/bookinfo/overlays/prod/kustomization.yaml` -> PR -> merge -> Argo syncs. Watch error rate and p95 in Grafana. Quick demo: `./scripts/canary-shift.sh 50 50 0`.

## 9. Observability
Open Grafana (`terraform output grafana_endpoint`), import Istio dashboards, build alerts on 5xx rate, p95 latency, and `istio_requests_total{response_code="403"}` spikes.

## 10. Resilience drills
`kubectl apply -f examples/fault-injection/reviews-delay.yaml` while running `k6 run -e BASE=http://<IP> tests/k6/load.js`. Delete the chaos VS afterwards.

## 11. Upgrade the mesh (canary revision upgrade)
```bash
az aks mesh get-upgrades -g $RG -n $AKS
az aks mesh upgrade start -g $RG -n $AKS --revision asm-1-31
# add the new revision's ConfigMap, relabel ONE namespace, restart, validate
kubectl label ns bookinfo istio.io/rev=asm-1-31 --overwrite
kubectl rollout restart deploy -n bookinfo
az aks mesh upgrade complete -g $RG -n $AKS     # or: az aks mesh upgrade rollback
```
Then update the three revision locations in Git so Terraform/GitOps match. Run `az aks mesh --help` to confirm flags in your CLI version.

## 12. Cleanup
`ENV=dev make destroy`
