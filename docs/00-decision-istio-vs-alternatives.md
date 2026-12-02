# Do companies still use Istio in the AI era? Is there a better tool?

## Short answer
Yes. Istio is still the most widely used service mesh in large enterprises, but it is used more deliberately than in 2020-2022. There is **no "AI tool" that replaces a service mesh**. AI tools (K8sGPT, Copilots, LLM reviewers) help *operate and review* a mesh. They don't do mTLS, traffic shifting or authorization.

## Evidence (verified when this repo was written, Dec 2026)
- CNCF's 2025 annual survey reportedly put Istio at ~36% of organizations running it in production (Envoy ~33%) -- as relayed by secondary sources; check the CNCF report.
- CNCF/SlashData show *developer-level* mesh usage is low (8% -> 11%, Q3'25 -> Q1'26) because platform teams hide the mesh from developers.
- Istio announced (KubeCon EU, Mar 2026) ambient multicluster (beta), Gateway API Inference Extension (beta) and experimental agentgateway for AI workloads.
- Microsoft ships a **managed Istio add-on for AKS** (revisions asm-1-28/29/30 on the support calendar). Ambient mode, multi-cluster, egress gateway and Gateway API for the add-on were NOT supported per Microsoft docs at time of writing -- re-check.
- Blog claims such as "68% choose Istio" or "72% run a mesh" in random articles conflict with CNCF data. Treat them with suspicion.

I cannot read private MNC repos. What is public: large enterprises overwhelmingly standardize on Istio (often via vendor distributions or cloud-managed add-ons), smaller teams pick Linkerd, and Cilium-heavy shops use Cilium's mesh features.

## Decision table
| Need | Pick |
|---|---|
| AKS, want Microsoft support, mTLS + L7 authz + canary + ingress | **Istio add-on (this repo)** |
| Ambient (sidecar-less), multi-cluster, egress gateway, Gateway API inference/AI gateway today | Self-managed Istio (Helm) |
| Small team, ~dozens of services, minimal ops, mTLS + golden metrics only | Linkerd (check current licensing/distribution terms for stable releases) |
| Already on Cilium, need L3/L4 identity + encryption, little L7 | Cilium (mesh features / WireGuard) |
| Nothing but "encrypt pod traffic" | Maybe no mesh at all: Cilium WireGuard + NetworkPolicy |

## Why this project uses the managed add-on
Platform teams in enterprises optimize for supportability and upgrade safety. Trade-off: fewer knobs. See `docs/prompts` for a variant prompt that targets self-managed Istio ambient.
