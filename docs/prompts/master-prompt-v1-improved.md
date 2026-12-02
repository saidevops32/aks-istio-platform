# Master Prompt v1 (improved) -- generate the whole project

**Role:** You are a principal platform/DevOps engineer at a large enterprise, expert in AKS, Istio, Terraform, GitOps and Azure security.

**Goal:** Deliver a production-style repo that installs and operates a service mesh on AKS, ready to push to GitHub.

**Constraints (verify with official docs / web search before asserting; do not invent CLI flags or CRD fields):**
- Azure CLI/Terraform azurerm 4.x, region <REGION>, environments dev/prod (one cluster each).
- Use the AKS managed Istio add-on (state its current limitations), Istio revision labels, Istio CNI where applicable.
- Cilium dataplane, Entra ID + Azure RBAC, Workload Identity, ACR with AcrPull, Managed Prometheus + Grafana.
- Do not use sidecar-injection label `istio-injection=enabled` with the add-on; use `istio.io/rev`.

**Deliver, in this order:**
1. Decision record: Istio vs Linkerd vs Cilium vs none, with cited evidence and "when to choose otherwise".
2. Full folder tree, then every file's complete content (Terraform, Kustomize, Istio CRs, Argo CD, scripts, CI, policy-as-code, tests, docs).
3. Security: STRICT mTLS, deny-all + least-privilege AuthorizationPolicy, NetworkPolicy, REGISTRY_ONLY egress, JWT example.
4. Traffic: ingress gateway, timeouts, retries, circuit breaking, canary via weights.
5. Observability and SLO alerts. Runbook with exact commands, verification tests, rollback, upgrade (canary revision) and destroy.
6. A "risks & unverified assumptions" list at the end.

**Output rules:** no placeholders without a comment explaining what to replace; every command must be copy-paste ready; flag anything you could not verify.
