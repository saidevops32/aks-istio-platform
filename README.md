# AKS + Istio Service Mesh Platform (production-style reference)

Managed **Istio add-on on AKS**, provisioned with **Terraform**, delivered with **GitOps (Argo CD)**, guarded by **policy-as-code**, observed with **Azure Managed Prometheus + Grafana**, with an **AI-era operations layer**.

```
Internet -> Azure LB -> Istio ingress gateway (aks-istio-ingress)
                          -> productpage -> details
                                         -> reviews (v1/v2/v3 canary) -> ratings
   mTLS STRICT everywhere | deny-all AuthorizationPolicy + explicit allows | Cilium NetworkPolicy underneath
```

## Quick start
1. Read `docs/00-decision-istio-vs-alternatives.md` (answers "is Istio still used? what about AI tools / Cilium / Linkerd?").
2. Follow `docs/02-step-by-step-runbook.md` top to bottom.
3. Prompts for AI assistants: `docs/prompts/`.

## Layout
| Path | Purpose |
|---|---|
| `infra/terraform` | VNet, AKS (Cilium, Entra RBAC, Istio add-on), ACR, Log Analytics, Managed Prometheus, Grafana |
| `platform/` | Cluster-wide mesh config: mesh ConfigMap, gateway, STRICT mTLS, telemetry, PodMonitor |
| `apps/bookinfo` | Demo microservices: base + mesh policies + dev/prod overlays |
| `gitops/argocd` | App-of-apps bootstrap |
| `policy/conftest` | CI policy gates (Rego) |
| `scripts/` | bootstrap, verify, canary, ACR mirror, destroy |
| `tests/k6` | Load test |
| `examples/` | JWT (Entra ID), fault injection, AI-agent egress control (not auto-deployed) |
| `ai/`, `AGENTS.md` | AI-assisted review/triage prompts and agent rules |
| `.github/` | CI, Terraform deploy via OIDC, CODEOWNERS, PR template |

## Cost warning
AKS + 6 D4ds_v5 nodes + Grafana costs real money. Run `make destroy ENV=dev` when done.
