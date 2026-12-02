# AI-era operations layer

AI does NOT replace the mesh. It sits on top of it: reviewing changes, explaining incidents, and (increasingly) being a workload the mesh must protect.

| Use | Tooling (examples) | Guardrail |
|---|---|---|
| PR review of mesh/IaC changes | LLM reviewer using `ai/prompts/review-istio-pr.md` + `istioctl analyze` + conftest | Human approves; deterministic policy checks are the gate, the LLM is advisory |
| Cluster diagnosis | K8sGPT, Azure Copilot / AKS troubleshooting assistants, Azure SRE tooling | Read-only RBAC; no write creds |
| Agent-assisted coding | Claude Code / Copilot using `AGENTS.md` | Branch + PR only; CI gates |
| Securing AI workloads | Sidecar REGISTRY_ONLY, ServiceEntry allow-list, per-agent AuthorizationPolicy (`examples/ai-workloads`) | Least-privilege agent identities |
| LLM-aware routing / inference gateway | Gateway API Inference Extension, agentgateway (Istio, beta/experimental per Istio's 2026 announcement) | Needs self-managed Istio; evaluate in a sandbox cluster first |
