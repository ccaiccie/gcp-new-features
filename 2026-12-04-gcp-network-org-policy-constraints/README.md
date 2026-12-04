# GCP Organization Policy for Networking: Safe Lab

Safe-by-default Terraform and `gcloud` lab companion for **GCP Organization Policy for Networking: Network Constraints, Dry Run and Safe Lab**.

## Safety & Cost Notice

- **Zero resources by default:** Every `enable_*` boolean variable in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` out of the box creates **zero** cloud resources.
- **Placeholder identifiers only:** `terraform.tfvars.example` and `cli-walkthrough.sh` use fake placeholder IDs (`example-lab-project-001`, `000000000000`). Never point this lab at a production organization.
- **Dry-run CLI script:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints commands. It never calls `gcloud auth login` or modifies any live policy.
- **Pricing caveat:** According to the official Google Cloud Resource Manager pricing page, use of the Cloud Resource Manager API and Cloud Asset API is free of charge, while using tags with other services (such as Cloud Storage) can incur charges, and dry-run policies require billing enabled on the project (and Cloud Audit Logs / Cloud Logging storage may incur separate charges). Prices vary; always verify current pricing on the official Google Cloud pricing page before opting in.
- **Non-retroactive enforcement:** Most organization policy constraints are not retroactive—existing resources continue operating while new or updated resources that violate the policy are blocked. Always test in dry-run mode first where supported.

## Files in This Lab

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `hashicorp/google` provider version constraints |
| `variables.tf` | Placeholder target variables and `enable_*` safety flags (all default `false`) |
| `main.tf` | `google_org_policy_policy` (`spec` and `dry_run_spec`) and `google_org_policy_custom_constraint` definitions |
| `outputs.tf` | Summary of enabled guardrails and any created policy names |
| `terraform.tfvars.example` | Copyable example variable file with placeholder values |
| `cli-walkthrough.sh` | Dry-run (`EXECUTE=0`) `gcloud org-policies` inspection and dry-run policy workflow |
| `.gitignore` | Ignores `.terraform/`, state files, `terraform.tfvars`, and local artifacts |

## Covered Network Constraints

1. `constraints/compute.vmExternalIpAccess` (List) — Controls which Compute Engine VM instances can use external IPv4 addresses.
2. `constraints/compute.restrictVpcPeering` (List) — Controls which VPC networks can peer with networks in the target scope.
3. `constraints/compute.restrictCloudNATUsage` (List) — Controls which subnetworks are allowed to use Cloud NAT.
4. `constraints/compute.restrictLoadBalancerCreationForTypes` (List) — Controls which internal or external load balancer types can be created (`in:INTERNAL`, `in:EXTERNAL`, or explicit type names).
5. `constraints/compute.skipDefaultNetworkCreation` (Boolean) — Skips automatic creation of the `default` VPC network in newly created projects.
6. `constraints/compute.managed.restrictProtocolForwardingCreationForTypes` (Managed, Dry-Run example) — Demonstrates `dry_run_spec` audit-only testing.
7. `custom.denyAutoModeVpcNetworks` (`google_org_policy_custom_constraint`) — High-level custom constraint placeholder using CEL (`resource.autoCreateSubnetworks == true`).

## Quick Validation (No Cloud Credentials Needed)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash ./cli-walkthrough.sh
```

## Official Documentation Sources

- Organization Policy Overview: https://docs.cloud.google.com/organization-policy/overview
- Organization Policy Constraints Reference: https://docs.cloud.google.com/organization-policy/reference/org-policy-constraints
- Apply Organization Policies: https://docs.cloud.google.com/organization-policy/apply-policies
- Test Organization Policies (Dry Run): https://docs.cloud.google.com/organization-policy/test-policies
- Create Custom Constraints: https://docs.cloud.google.com/organization-policy/create-custom-constraints
- Hierarchy Evaluation: https://docs.cloud.google.com/organization-policy/hierarchy-evaluation
- Scope Policies with Tags: https://docs.cloud.google.com/organization-policy/scope-policies
- Restrict Services: https://docs.cloud.google.com/organization-policy/restrict-services
- Organization Policy Audit Logging: https://docs.cloud.google.com/organization-policy/audit-logging
- VPC Network Overview: https://docs.cloud.google.com/vpc/docs/vpc
- VPC Network Peering: https://docs.cloud.google.com/vpc/docs/vpc-peering
- Shared VPC Overview: https://docs.cloud.google.com/vpc/docs/shared-vpc
- Cloud NAT Overview: https://docs.cloud.google.com/nat/docs/overview
- Cloud Load Balancing Overview: https://docs.cloud.google.com/load-balancing/docs/load-balancing-overview
- gcloud org-policies set-policy: https://docs.cloud.google.com/sdk/gcloud/reference/org-policies/set-policy
- gcloud org-policies list: https://docs.cloud.google.com/sdk/gcloud/reference/org-policies/list
- gcloud org-policies describe: https://docs.cloud.google.com/sdk/gcloud/reference/org-policies/describe
- Resource Manager Pricing: https://cloud.google.com/resource-manager/pricing
- Terraform `google_org_policy_policy`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/org_policy_policy
- Terraform `google_org_policy_custom_constraint`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/org_policy_custom_constraint
