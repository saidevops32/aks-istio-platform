# Instructions for AI coding agents (Claude Code, GitHub Copilot, Cursor, etc.)

You are working in a production-style AKS + Istio platform repo.

## Hard rules
- NEVER weaken security: PeerAuthentication must stay STRICT; no `AuthorizationPolicy` with empty `rules` + ALLOW; no wildcard principals.
- NEVER commit secrets, subscription IDs, tenant IDs, kubeconfigs, or tfstate.
- Namespaces use `istio.io/rev: <revision>` (AKS add-on), NOT `istio-injection=enabled`.
- The managed add-on does NOT allow IstioOperator/WasmPlugin/ProxyConfig, has no ambient mode, no egress gateway, no multi-cluster. Do not generate those for this cluster.
- Istio revision strings must match across: infra/terraform/envs/*.tfvars, platform/mesh/meshconfig.yaml, apps/bookinfo/base/namespace.yaml.
- Every change = PR. Run `make validate lint` before proposing.

## Style
- Kustomize base/overlays. One concern per file. Comment the *why*.
- Prefer smallest-privilege AuthorizationPolicies (named service account principals + methods + paths).

## When unsure
- Say so. Point to the official doc; do not invent CRD fields or Azure CLI flags. Verify with `az aks mesh --help` and `istioctl analyze`.
