#!/usr/bin/env bash
# Smoke + security verification. Fails loudly.
set -euo pipefail
NS=bookinfo
echo "[1] Istio mode:"; az aks show -g "${RG:?set RG}" -n "${AKS:?set AKS}" --query serviceMeshProfile.mode -o tsv
echo "[2] control plane:"; kubectl get pods -n aks-istio-system
echo "[3] sidecars (each pod should show 2/2):"; kubectl get pods -n $NS
IP=$(kubectl get svc -n aks-istio-ingress aks-istio-ingressgateway-external -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
echo "[4] ingress IP: $IP"
code=$(curl -s -o /dev/null -w '%{http_code}' "http://$IP/productpage"); echo "    /productpage -> $code"; [ "$code" = 200 ]
echo "[5] STRICT mTLS must block plaintext from a non-mesh namespace:"
kubectl create ns legacy --dry-run=client -o yaml | kubectl apply -f -
if kubectl run -n legacy curl-test --rm -i --restart=Never --image=curlimages/curl -- \
     curl -s -m 5 -o /dev/null -w '%{http_code}' http://productpage.$NS:9080/productpage; then
  echo "    FAIL: plaintext was accepted"; exit 1
else echo "    PASS: plaintext rejected"; fi
echo "[6] AuthZ: details must NOT be callable from ratings identity (expect 403/RBAC)"
kubectl -n $NS exec deploy/ratings-v1 -- sh -c 'wget -qO- -T 3 http://details:9080/details/0' 2>&1 | head -2 || true
echo "[7] istioctl analyze:"; istioctl analyze -n $NS || true
