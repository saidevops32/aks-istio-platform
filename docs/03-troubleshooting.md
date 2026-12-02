# Troubleshooting
| Symptom | Likely cause | Check / fix |
|---|---|---|
| Pods 1/1, no sidecar | Namespace label wrong | Need `istio.io/rev=<rev>`; `kubectl get ns bookinfo --show-labels`; restart pods |
| Gateway returns 404 | VS gateway ref wrong or host mismatch | `istioctl analyze -A`; gateway ref must be `aks-istio-ingress/public-gateway` |
| 403 RBAC: access denied | AuthorizationPolicy principal wrong | `kubectl get sa -n aks-istio-ingress`; principal = `cluster.local/ns/<ns>/sa/<sa>` |
| Everything 503 after NetworkPolicy | istiod/DNS egress blocked | Allow egress to aks-istio-system and kube-system:53 |
| Mesh config ignored | ConfigMap name != revision, or unsupported key | `istio-shared-configmap-<rev>` in aks-istio-system; add-on allows only a subset |
| Terraform wants to remove metrics link | Out-of-band `az aks update` | `ignore_changes = [monitor_metrics]` is set; keep it |
| CRD blocked (IstioOperator, WasmPlugin...) | Add-on restriction | Use self-managed Istio if truly required |
Useful: `istioctl proxy-status`, `istioctl analyze -A`, `kubectl logs <pod> -c istio-proxy`.
