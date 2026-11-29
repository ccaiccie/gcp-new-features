# Google Cloud Armor Rate Limiting & Ban Rules Lab

Practice lab for configuring Google Cloud Armor rate-limiting rules (`throttle` and `rate-based-ban`) in **preview mode** on a **Global External Application Load Balancer**, inspecting Cloud Logging entries, promoting the rule to enforce mode, and tearing everything down cleanly.

> **COST WARNING:** An External Application Load Balancer, a Compute Engine backend VM, and a Google Cloud Armor security policy **bill continuously until they are deleted**. To prevent accidental charges, `create_billable_lb_and_policy` defaults to `false`. With the default setting, `terraform apply` creates only the free VPC, subnet, and firewall rule. Always run `terraform destroy` when finished.

---

## Architecture

1. **VPC & Subnet** (`google_compute_network`, `google_compute_subnetwork`, `google_compute_firewall`) — free foundation.
2. **Backend** (`google_compute_instance_template`, `google_compute_instance_group_manager`, `google_compute_health_check`) — opt-in.
3. **Global External Application Load Balancer** (`google_compute_global_address`, `google_compute_backend_service`, `google_compute_url_map`, `google_compute_target_http_proxy`, `google_compute_global_forwarding_rule`) — opt-in, with backend request logging enabled at `sample_rate = 1.0`.
4. **Cloud Armor Backend Security Policy** (`google_compute_security_policy`, `type = "CLOUD_ARMOR"`) — opt-in, with:
   - **Priority `1000`**: `throttle` rule, `preview = true`, `enforce_on_key = "IP"`, `rate_limit_threshold = 100 requests / 60s`, `conform_action = "allow"`, `exceed_action = "deny(429)"`.
   - **Priority `2147483647`**: default `allow` rule.

---

## Prerequisites

- Google Cloud project with billing enabled and Compute Engine API (`compute.googleapis.com`) enabled.
- IAM permissions: `roles/compute.securityAdmin` (manage Cloud Armor security policies) and `roles/compute.networkAdmin` (attach policies to backend services and manage load balancers), or equivalent project permissions.
- [Terraform](https://developer.hashicorp.com/terraform) `>= 1.5.0` and `gcloud` CLI authenticated (`gcloud auth login` and `gcloud auth application-default login`).

---

## Step 1: Safe Dry Run (No Billable Resources)

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set your project_id
# Leave create_billable_lb_and_policy = false

terraform init
terraform plan
terraform apply
```

---

## Step 2: Opt In to the Billable Lab Stack

Edit `terraform.tfvars` and set:

```hcl
create_billable_lb_and_policy = true
rule_preview_mode             = true
```

Apply and note the `load_balancer_ip` output:

```bash
terraform plan
terraform apply
```

Wait 2–5 minutes for the Global External Application Load Balancer and nginx backend health check to become ready.

---

## Step 3: Trigger the Preview-Mode Rule and Read the Logs

Send a short burst of HTTP requests exceeding 100 requests in 60 seconds from your workstation (replace `LB_IP` with the `load_balancer_ip` output):

```bash
for i in $(seq 1 120); do
  curl -s -o /dev/null -w "%{http_code}\n" "http://LB_IP/"
done | sort | uniq -c
```

Because `preview = true`, every request still receives HTTP `200`, while Cloud Armor logs what it **would** have done.

### Inspect in Cloud Logging (Logs Explorer)

Open **Cloud Armor policies** in the Google Cloud console, click **Actions > View logs**, or query Logs Explorer directly:

```text
resource.type="http_load_balancer"
jsonPayload.previewSecurityPolicy.name="ca-ratelimit-lab-policy"
```

Look for:
- `jsonPayload.previewSecurityPolicy.priority`: `1000`
- `jsonPayload.previewSecurityPolicy.configuredAction`: `"THROTTLE"`
- `jsonPayload.previewSecurityPolicy.outcome`: `"DENY"` (once over threshold)
- `jsonPayload.previewSecurityPolicy.rateLimitAction.outcome`: `"RATE_LIMIT_THRESHOLD_CONFORM"` or `"RATE_LIMIT_THRESHOLD_EXCEED"`
- `jsonPayload.enforcedSecurityPolicy.priority`: `2147483647` (`ALLOW`, because preview mode continues evaluation to the next matching rule)

---

## Step 4: Switch from Preview to Enforce Mode

Either set `rule_preview_mode = false` in `terraform.tfvars` and run `terraform apply`, **or** use `gcloud`:

```bash
gcloud compute security-policies rules update 1000 \
  --security-policy=ca-ratelimit-lab-policy \
  --no-preview
```

Re-run the request burst and verify HTTP `429` responses appear, and Cloud Logging now records `jsonPayload.enforcedSecurityPolicy.configuredAction="THROTTLE"` and `jsonPayload.statusDetails="denied_by_security_policy"`.

---

## Step 5 (Optional): Convert Throttle to Rate-Based Ban with `gcloud`

Cloud Armor allows converting an existing `throttle` rule into a `rate-based-ban` rule (note: this is one-way; you cannot convert `rate-based-ban` back to `throttle`):

```bash
gcloud compute security-policies rules update 1000 \
  --security-policy=ca-ratelimit-lab-policy \
  --action=rate-based-ban \
  --ban-duration-sec=300
```

---

## Step 6: Destroy Everything (Stop Billing)

A Cloud Armor security policy cannot be deleted while still attached to a backend service; `terraform destroy` handles the dependency order automatically:

```bash
terraform destroy
```

Verify in the Google Cloud console (or with `gcloud compute forwarding-rules list` and `gcloud compute security-policies list`) that no lab load balancer, VM, or security policy remains.

---

## Official Sources

- [Google Cloud Armor Security Policy Overview](https://cloud.google.com/armor/docs/security-policy-overview)
- [Google Cloud Armor Rate Limiting Overview](https://cloud.google.com/armor/docs/rate-limiting-overview)
- [Configure Rate Limiting](https://cloud.google.com/armor/docs/configure-rate-limiting)
- [Per-Request Logging](https://cloud.google.com/armor/docs/request-logging)
- [Google Cloud Armor Pricing](https://cloud.google.com/armor/pricing)
- [Google Cloud Armor Quotas and Limits](https://cloud.google.com/armor/quotas)
- [Terraform `google_compute_security_policy` Resource](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_security_policy)
