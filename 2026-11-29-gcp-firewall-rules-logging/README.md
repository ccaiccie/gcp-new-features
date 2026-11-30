# Google Cloud Firewall Rules Logging & Policy Rules Logging — Safe Lab

This lab accompanies the Network Technician lecture on **Google Cloud Firewall Rules Logging** and **Firewall Policy Rules Logging**.

## Safety & Cost Notice

- **Safe by default:** Every `enable_*` flag in `variables.tf` defaults to `false`. Running `terraform apply` with default settings creates **zero** VPC networks, firewall rules, firewall policies, or Cloud Logging sinks.
- **Cost warning when opting in:** If you opt in and enable logging, **Cloud Logging ingestion and storage can incur charges**. Omitting optional metadata fields (`exclude-all` in `gcloud` or `EXCLUDE_ALL_METADATA` in Terraform) can help reduce storage costs. Always check current official pricing before enabling logging in production or high-traffic environments:
  - Cloud Logging pricing: https://cloud.google.com/stackdriver/pricing
  - Cloud NGFW / Firewall pricing: https://cloud.google.com/firewall/pricing
  - Compute Engine pricing: https://cloud.google.com/compute/all-pricing

## Key Concepts Covered

1. **Per-rule auditing:** Logging is enabled individually per rule, for allow or deny, and for ingress or egress.
2. **Protocol scope:** Firewall Rules Logging records **TCP and UDP connections only**. For other protocols, refer to official alternatives noted in the documentation, such as out-of-band integration.
3. **Allow vs. Deny behavior:**
   - **Allow + logging:** Logs a single connection record when the connection is initiated in the direction the rule applies. Reply traffic is allowed statefully and is not logged, and the allow record does not repeat every 5 seconds.
   - **Deny + logging:** Logs each dropped packet for a unique 5-tuple as a failed connection attempt, repeating every 5 seconds while matching packets continue.
4. **Timing & 10-minute idle rule:** Logging is connection-based, not per packet. Each packet resets the 10-minute idle timer. Enabling logging on a rule that matches an already-active connection will not emit a new entry until the connection is idle for at least 10 minutes and a new packet arrives.
5. **Metadata control:** `include-all` (default) vs `exclude-all` in `gcloud`, and `log_config { metadata = "INCLUDE_ALL_METADATA" | "EXCLUDE_ALL_METADATA" }` in Terraform `google_compute_firewall` (do not use the deprecated `enable_logging` argument).
6. **Unsupported rules:** Logging is not supported for rules in legacy networks, or for implied deny-ingress and implied allow-egress rules in a regular VPC.
7. **Rate limits:** Connection logging limits depend on the VM machine type for regular VPC networks.
8. **Contrast:** Use **VPC Flow Logs** for continuous visibility into long-lived streams that never go idle. **Firewall Insights** consumes Firewall Rules Logging data for TCP and UDP metrics.

## Files in This Lab

- `versions.tf` — Terraform and Google provider version constraints.
- `variables.tf` — All opt-in flags (defaulting to `false`) and validated metadata options.
- `main.tf` — Opt-in VPC network, allow/deny VPC firewall rules using `log_config`, global network firewall policy + rule using `enable_logging`, and optional Cloud Logging sink.
- `outputs.tf` — Safe-mode summary and created resource names.
- `terraform.tfvars.example` — Sample variable values.
- `cli-walkthrough.sh` — Safe-by-default (dry-run) `gcloud` CLI walkthrough for VPC firewall rules, network firewall policy rules, and `gcloud logging read`.
- `.gitignore` — Standard Terraform ignores.

## Validate Locally (No Cloud Resources Created)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Dry-Run the `gcloud` Walkthrough

```bash
bash cli-walkthrough.sh
```

To execute the commands against a real project, set `PROJECT_ID` and pass `--execute`, and run the cleanup commands printed at the end when done.

## Official Documentation

- VPC Firewall Rules Logging: https://docs.cloud.google.com/firewall/docs/manage-vpc-firewall-rules-logging
- Firewall Policy Rules Logging Overview: https://docs.cloud.google.com/firewall/docs/firewall-policy-rules-logging-overview
- VPC Firewall Rules Logging Format: https://cloud.google.com/firewall/docs/vpc-firewall-rules-logging-format
- Firewall Policy Rules Logging Format: https://cloud.google.com/firewall/docs/firewall-policy-rules-logging-format
- Connection Logging Limits: https://cloud.google.com/vpc/docs/quotas#connection_logging_limits
- Terraform `google_compute_firewall`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_firewall
- Terraform `google_compute_network_firewall_policy_rule`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_network_firewall_policy_rule
- Cloud Logging Pricing: https://cloud.google.com/stackdriver/pricing
- Cloud NGFW / Firewall Pricing: https://cloud.google.com/firewall/pricing
