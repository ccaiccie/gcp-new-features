# GKE Agent Governance — Safe-by-Default Lab

Intended public repository location:
`https://github.com/ccaiccie/gcp-new-features/tree/main/2026-12-01-gcp-agent-governance-gke`

This lab pairs with the **Network Technician** YouTube lecture on **Google Cloud Agent Governance for GKE**:
- MCP-aware Agent Gateway ingress (`GCPAgentGateway`, **Preview**)
- Tool-level authorization (`GCPAuthzPolicy`, **Preview**)
- Ambient egress to Secure Web Proxy and IAP (`GCPEgressPolicy`, **Preview**)
- East-west per-namespace L7 agent policies (**Gated Preview**)
- SPIFFE Agent Identity and Agent Registry
- Model Armor content screening (`GCPExtensionBinding` and Service Extensions)
- Agent-context observability and Network Services Monitoring

## Cost and Safety Warning

> **WARNING:** Do **not** attach this lab to a production GKE cluster and do **not** route live agent traffic through a paid Secure Web Proxy or regional Application Load Balancer.
>
> - Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform apply` with default settings creates **zero** billable Google Cloud resources.
> - `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode), printing commands without modifying your project or cluster.
> - Only opt in inside a dedicated, non-production sandbox project, and destroy every created resource immediately after testing.

## Feature Availability (Per Official Google Cloud Docs)

| Capability | Status (per official docs) | Notes |
| --- | --- | --- |
| GKE Ambient Networking | Generally Available (Nov 20, 2026) | Sidecar-less per-node L4 Envoy proxy, mTLS, Traffic Director, Network Services Monitoring |
| Governed Client Access (Ingress) | Preview | Requires GKE `1.37.1-gke.1697000` or later, select regions |
| Governed Agent Outbound Access (Egress) | Preview | Ambient namespace + `GCPEgressPolicy` -> `GCPBackend` -> Secure Web Proxy + IAP + Model Armor |
| Governed Agent Outbound Access (East-West) | Gated Preview | Per-namespace L7 proxy (`gke-ambient-cluster-proxy`); requires preview sign-up |
| Agent Sandbox Governance | Coming Soon | Network governance for isolated Agent Sandbox workloads |

## Why Both Terraform and `cli-walkthrough.sh`?

Per the official Google Cloud documentation, foundational VPC/subnet and API enablement resources have official Terraform resources in the `hashicorp/google` provider (`google_project_service`, `google_compute_network`, `google_compute_subnetwork` with `REGIONAL_MANAGED_PROXY`).

However, the preview Kubernetes CRDs (`GCPAgentGateway`, `GCPAuthzPolicy`, `GCPEgressPolicy`, `GCPExtensionBinding`, `GCPBackend`) and preview/beta control-plane CLI workflows (`gcloud beta network-services agent-gateways`, `gcloud beta service-extensions extension-bindings`, `gcloud model-armor templates`) do **not** have stable dedicated Terraform provider resources yet. Those steps live in `cli-walkthrough.sh` with `EXECUTE=0` by default so you can inspect and dry-run every command safely.

## Quick Validation (Zero Cost)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash ./cli-walkthrough.sh
```

To review a zero-resource plan against a sandbox project (requires `gcloud auth application-default login` and a copied `terraform.tfvars`):

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
```

## Official Google Cloud Sources

- [Govern AI agents for GKE with Agent Gateway (Google Cloud Blog)](https://cloud.google.com/blog/products/networking/govern-ai-agents-for-gke-with-agent-gateway)
- [Ambient networking for GKE: sidecarless service mesh (Google Cloud Blog)](https://cloud.google.com/blog/products/networking/ambient-networking-for-gke-sidecarless-service-mesh)
- [Agent Gateway for GKE overview](https://docs.cloud.google.com/gemini-enterprise-agent-platform/govern/gateways/gke-overview)
- [Set up Agent Gateway for governed client access on GKE](https://docs.cloud.google.com/gemini-enterprise-agent-platform/govern/gateways/set-up-gke-ingress)
- [Set up Agent Gateway for governed agent outbound access on GKE](https://docs.cloud.google.com/gemini-enterprise-agent-platform/govern/gateways/set-up-gke-egress)
- [Configure ambient Agent Gateway (east-west)](https://docs.cloud.google.com/kubernetes-engine/docs/how-to/ambient-agent-gateway)
- [Ambient networking overview](https://docs.cloud.google.com/kubernetes-engine/docs/concepts/ambient-overview)
- [Agent Identity overview](https://docs.cloud.google.com/iam/docs/agent-identity-overview)
- [Agent Registry overview](https://docs.cloud.google.com/agent-registry/overview)
- [Model Armor overview](https://docs.cloud.google.com/model-armor/overview)
- [Network Services Monitoring overview](https://docs.cloud.google.com/network-intelligence-center/docs/network-services-monitoring/overview)
