# Architecture

```mermaid
flowchart LR
  U[User] --> LB[Azure Load Balancer] --> GW[Istio ingress gateway]
  subgraph AKS[AKS - Cilium dataplane, Entra RBAC]
    GW --> PP[productpage]
    PP --> D[details]
    PP --> R[reviews v1/v2/v3]
    R --> RT[ratings]
    ISTIOD[istiod - managed] -. xDS + certs .-> GW
    ISTIOD -.-> PP
    ARGO[Argo CD] -. syncs Git .-> AKS
  end
  AKS -- metrics --> PROM[Azure Managed Prometheus] --> GRAF[Managed Grafana]
  GH[GitHub repo + CI + policy gates] --> ARGO
  ACR[ACR] --> AKS
```

## Layers of defence
1. Entra ID + Azure RBAC for humans; Workload Identity for pods (no secrets).
2. Cilium NetworkPolicy: default deny, L3/L4.
3. Istio STRICT mTLS: encrypted + authenticated service identity.
4. Istio AuthorizationPolicy: deny-all + explicit service-to-service allows.
5. Sidecar REGISTRY_ONLY: no unexpected egress.
6. CI policy gates (conftest) + Azure Policy.

## Environments
One cluster per environment (dev/stage/prod) with separate tfvars, Argo overlay and state file. Namespaces are identical across clusters so principals/policies don't change.
