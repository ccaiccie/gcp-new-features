# Google Cloud DNS Response Policies and Rules — Practice Lab

This practice lab lets a network technician deploy, verify, and tear down a Google Cloud DNS response policy with a wildcard **local-data** rule and an exact-match **bypass (passthru)** rule using either Terraform or `gcloud`.

> **Cost Warning:** Cloud DNS has **no free tier** and bills for lookups and other items listed on the official pricing page (https://cloud.google.com/dns/pricing). To protect your budget, this Terraform lab defaults `create_response_policy = false` so `terraform plan` and `terraform apply` create **zero resources** until you explicitly opt in. Always run the destroy/cleanup steps immediately after finishing your tests.

## Prerequisites

- A Google Cloud project with the Cloud DNS API enabled (`dns.googleapis.com`).
- An existing VPC network (note: Google Cloud enforces a hard limit of **1 response policy per VPC network**).
- IAM role `roles/dns.admin` (or the granular `dns.responsePolicies.*`, `dns.networks.bindDNSResponsePolicy`, and `dns.responsePolicyRules.*` permissions).
- Terraform `>= 1.5.0` and/or Google Cloud CLI (`gcloud`), authenticated to your project.

## What This Lab Creates (When Opted In)

Using safe RFC 5737 documentation IP addresses (`192.0.2.10`) and fictional example domains:

1. **Response Policy** (`google_dns_response_policy`): `nt-demo-response-policy`, bound to your existing VPC network.
2. **Wildcard Local-Data Rule** (`google_dns_response_policy_rule`, GA `google` provider): matches `*.internal-demo.example.` and returns `A 192.0.2.10` (TTL `300`).
3. **Exact Bypass Rule** (`google_dns_response_policy_rule`, `google-beta` provider): matches `bypass.internal-demo.example.` with `behavior = "bypassResponsePolicy"` so queries for that exact name skip the wildcard rule and continue down the VPC name resolution order.

> **Provider Note:** In the official HashiCorp Google Terraform provider documentation, the `behavior` attribute on `google_dns_response_policy_rule` is marked **Beta**, so `exact_bypass` explicitly uses `provider = google-beta`.

---

## Option A: Terraform Workflow

### 1. Initialize and Safe Dry Run (Zero Resources)

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set project_id and vpc_network_name
# Leave create_response_policy = false for the initial check

terraform init
terraform plan
```

Expected output: `No changes. Your infrastructure matches the configuration.`

### 2. Opt In and Apply

Edit `terraform.tfvars` and set:

```hcl
create_response_policy = true
```

Then preview and apply:

```bash
terraform plan
terraform apply
```

### 3. Verify Control Plane & Data Plane

Verify the policy and rules with `gcloud`:

```bash
gcloud dns response-policies describe nt-demo-response-policy
gcloud dns response-policies rules list nt-demo-response-policy
```

From a Compute Engine VM inside the bound VPC network (configured to use the metadata resolver `169.254.169.254`):

```bash
# Matches *.internal-demo.example. -> returns 192.0.2.10
dig @169.254.169.254 app.internal-demo.example +short

# Matches exact bypass rule -> skips policy and continues normal resolution (NXDOMAIN for .example)
dig @169.254.169.254 bypass.internal-demo.example
```

### 4. Destroy (Cleanup)

```bash
terraform destroy
```

Confirm that Terraform deletes both `google_dns_response_policy_rule` resources and the `google_dns_response_policy`. Because the VPC network is referenced via a `data` source, your VPC network is left untouched.

---

## Option B: `gcloud` CLI Workflow

### Create Policy & Rules

```bash
export POLICY_NAME="nt-demo-response-policy"
export VPC_NETWORK="default"

# 1. Create the response policy and bind it to your VPC network
gcloud dns response-policies create "${POLICY_NAME}" \
  --networks="${VPC_NETWORK}" \
  --description="Practice lab response policy"

# 2. Add wildcard local-data rule
gcloud dns response-policies rules create wildcard-local-data-rule \
  --response-policy="${POLICY_NAME}" \
  --dns-name="*.internal-demo.example." \
  --local-data=name="*.internal-demo.example.",type="A",ttl=300,rrdatas="192.0.2.10"

# 3. Add exact-match bypass (passthru) rule
gcloud dns response-policies rules create exact-bypass-rule \
  --response-policy="${POLICY_NAME}" \
  --dns-name="bypass.internal-demo.example." \
  --behavior=bypassResponsePolicy
```

### Inspect

```bash
gcloud dns response-policies list
gcloud dns response-policies describe "${POLICY_NAME}"
gcloud dns response-policies rules list "${POLICY_NAME}"
gcloud dns response-policies rules describe exact-bypass-rule \
  --response-policy="${POLICY_NAME}"
```

### Teardown (Required Order)

Google Cloud does not allow deleting a response policy while it still contains rules or is associated with a VPC network. Delete rules first, detach networks second, then delete the policy:

```bash
# 1. Delete rules
gcloud dns response-policies rules delete exact-bypass-rule \
  --response-policy="${POLICY_NAME}"
gcloud dns response-policies rules delete wildcard-local-data-rule \
  --response-policy="${POLICY_NAME}"

# 2. Detach all VPC networks
gcloud dns response-policies update "${POLICY_NAME}" --networks=""

# 3. Delete the response policy
gcloud dns response-policies delete "${POLICY_NAME}"

# 4. Confirm removal
gcloud dns response-policies list
```

---

## Official Sources

- Manage response policies and rules: https://cloud.google.com/dns/docs/zones/manage-response-policies
- DNS policies overview: https://cloud.google.com/dns/docs/policies-overview
- Cloud DNS overview: https://cloud.google.com/dns/docs/overview
- VPC name resolution order: https://cloud.google.com/dns/docs/vpc-name-res-order
- Quotas and limits: https://cloud.google.com/dns/quotas
- Cloud DNS pricing: https://cloud.google.com/dns/pricing
- IAM access control: https://cloud.google.com/dns/docs/access-control
- Terraform `google_dns_response_policy`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_response_policy
- Terraform `google_dns_response_policy_rule`: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_response_policy_rule
