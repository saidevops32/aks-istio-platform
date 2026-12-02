# AI-era playbook

1. **Guardrails first**: deterministic checks (terraform validate, kubeconform, conftest, istioctl analyze) are the gate; LLMs are advisory.
2. **Read-only by default**: AI diagnostic tools get read-only Kubernetes RBAC and Prometheus query access.
3. **Agents work via PRs**: branch protection + CODEOWNERS apply to humans and agents.
4. **Treat AI agents as untrusted workloads**: own namespace, own ServiceAccount, REGISTRY_ONLY egress, authz allow-list (`examples/ai-workloads`).
5. **Log everything**: access logs + Argo history + PR history = audit trail for AI-made changes.
6. **Re-verify vendor claims**: managed-add-on limits and AI-gateway features (Inference Extension, agentgateway, ambient) were beta/experimental or unsupported in the add-on when this repo was written.
