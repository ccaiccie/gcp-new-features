# Google Cloud VPC Flow Logs Practice Lab (2026)

Practice lab for troubleshooting with **Google Cloud VPC Flow Logs** using the **Network Management API**, **TCP connection logging**, **dropped-traffic records**, and **Cloud NAT annotations and drop reasons**.

> **Cost Warning:** Compute Engine VMs, Cloud NAT gateways (hourly gateway + data processing charges), and VPC Flow Logs ingestion and storage in Cloud Logging **bill until they are deleted or logging is disabled**. Always pause or disable flow logs and run `terraform destroy` when you finish the lab.

---

## Official Documentation Sources

- VPC Flow Logs overview: https://docs.cloud.google.com/vpc/docs/flow-logs
- About VPC Flow Logs records (record format, dropped traffic, drop reasons, CEL filtering): https://docs.cloud.google.com/vpc/docs/about-flow-logs-records
- Configure VPC Flow Logs (Network Management API, gcloud, REST API): https://docs.cloud.google.com/vpc/docs/using-flow-logs
- Access flow logs (Logs Explorer queries, Shared VPC, duplicate logs): https://docs.cloud.google.com/vpc/docs/access-flow-logs
- VPC release notes (2026 GA dates): https://docs.cloud.google.com/vpc/docs/release-notes

---

## What This Lab Builds

- Custom VPC (`flow-lab-vpc`) and regional subnet (`flow-lab-subnet`, `10.20.0.0/24`)
- Two private `e2-micro` VMs with no external IPs: `flow-lab-client` and `flow-lab-target` (HTTP listener on port `8080`)
- Firewall rules: IAP SSH (`35.235.240.0/20`), internal subnet traffic (`80`, `443`, `8080`, ICMP), and an explicit **egress deny rule on TCP 8443** targeting `flow-client`
- Cloud Router + Cloud NAT with static port allocation and `min_ports_per_vm = 64` so concurrent outbound connections can trigger `NAT_OUT_OF_PORTS`
- Two `google_network_management_vpc_flow_logs_config` resources:
  - `flow-lab-subnet-flows` (subnet scope, `ENABLED`)
  - `flow-lab-network-flows` (VPC network scope, `DISABLED` by default to avoid duplicate logs and double billing; set `network_flow_logs_state = "ENABLED"` if you want to test network scope)

### Known Terraform Provider Gap (as of November 27, 2026)

The `hashicorp/google` provider resource `google_network_management_vpc_flow_logs_config` does not yet expose an argument for TCP connection logging. Enable TCP connection logging right after `terraform apply` using `gcloud` or the Network Management REST API (Step 2 below).

Dropped-traffic records (`disposition = "DROPPED"`) are generated automatically by VPC Flow Logs — no extra Terraform toggle is required.

---

## Step 1: Deploy with Terraform

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set your project_id

terraform init
terraform plan
terraform apply
```

---

## Step 2: Enable TCP Connection Logging (gcloud or REST API)

### Option A: gcloud CLI

```bash
gcloud network-management vpc-flow-logs-configs update flow-lab-subnet-flows \
  --location=global \
  --connection-logging=enabled \
  --project=YOUR_PROJECT_ID
```

Verify the configuration:

```bash
gcloud network-management vpc-flow-logs-configs describe flow-lab-subnet-flows \
  --location=global \
  --project=YOUR_PROJECT_ID
```

### Option B: Network Management REST API

```bash
curl -X PATCH \
  -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  -H "Content-Type: application/json" \
  "https://networkmanagement.googleapis.com/v1/projects/YOUR_PROJECT_ID/locations/global/vpcFlowLogsConfigs/flow-lab-subnet-flows?updateMask=connectionLogging" \
  -d '{"connectionLogging": "ENABLED"}'
```

---

## Step 3: Generate Test Traffic

Connect to `flow-lab-client` through IAP:

```bash
gcloud compute ssh flow-lab-client \
  --zone=us-central1-a \
  --tunnel-through-iap \
  --project=YOUR_PROJECT_ID
```

Run three short tests from `flow-lab-client` (replace `TARGET_IP` with `terraform output -raw target_vm_internal_ip`):

```bash
# 1. Normal internal TCP connection (triggers SRC/EGRESS and DEST/INGRESS connection_direction)
for i in $(seq 1 5); do
  curl -sS --max-time 3 "http://TARGET_IP:8080/" >/dev/null
done

# 2. Egress firewall-blocked TCP 8443 (triggers FIREWALL_DENY drop record on SRC)
nc -zv -w 2 TARGET_IP 8443 || true

# 3. Burst concurrent outbound HTTPS connections to exhaust the 64-port Cloud NAT budget
for i in $(seq 1 90); do
  curl -sS --max-time 5 "https://example.com/?req=$i" >/dev/null 2>&1 &
done
wait
```

Wait 15–30 seconds for the 5-second aggregation intervals to flush to Cloud Logging.

---

## Step 4: Query in Logs Explorer and Log Analytics

### Logs Explorer — TCP Connection Events (`connection_direction`)

```text
resource.type="vpc_flow_logs_config"
logName="projects/YOUR_PROJECT_ID/logs/networkmanagement.googleapis.com%2Fvpc_flows"
resource.labels.name="flow-lab-subnet-flows"
jsonPayload.connection_direction:*
```

### Logs Explorer — All Dropped-Traffic Records

```text
resource.type="vpc_flow_logs_config"
logName="projects/YOUR_PROJECT_ID/logs/networkmanagement.googleapis.com%2Fvpc_flows"
resource.labels.name="flow-lab-subnet-flows"
jsonPayload.disposition="DROPPED"
```

### Logs Explorer — Cloud NAT Drops (`NAT_OUT_OF_PORTS`)

```text
resource.type="vpc_flow_logs_config"
logName="projects/YOUR_PROJECT_ID/logs/networkmanagement.googleapis.com%2Fvpc_flows"
jsonPayload.disposition="DROPPED"
jsonPayload.drop_reason=("NAT_OUT_OF_PORTS" OR "NAT_OUT_OF_CONNECTIONS" OR "NAT_ENDPOINT_INDEPENDENT_CONFLICT")
```

### Log Analytics (SQL) — Drop Counts by Reason and VM

```sql
SELECT
  JSON_VALUE(json_payload, '$.drop_reason') AS drop_reason,
  JSON_VALUE(json_payload, '$.reporter') AS reporter,
  JSON_VALUE(json_payload, '$.src_instance.vm_name') AS src_vm,
  JSON_VALUE(json_payload, '$.nat_gateway_details.gateway_name') AS nat_gateway,
  COUNT(*) AS drop_records,
  SUM(CAST(JSON_VALUE(json_payload, '$.packets_dropped') AS INT64)) AS est_packets_dropped
FROM `YOUR_PROJECT_ID.global._Default._AllLogs`
WHERE log_name = 'projects/YOUR_PROJECT_ID/logs/networkmanagement.googleapis.com%2Fvpc_flows'
  AND JSON_VALUE(json_payload, '$.disposition') = 'DROPPED'
  AND timestamp > TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 1 HOUR)
GROUP BY 1, 2, 3, 4
ORDER BY drop_records DESC;
```

---

## Step 5: Cost Control & Cleanup (Required)

### Pause VPC Flow Logs Immediately (without deleting the config)

```bash
gcloud network-management vpc-flow-logs-configs update flow-lab-subnet-flows \
  --location=global \
  --state=disabled \
  --project=YOUR_PROJECT_ID
```

### Destroy All Lab Resources

```bash
terraform destroy
```

### Verify Nothing Remains

```bash
gcloud network-management vpc-flow-logs-configs list --location=global --project=YOUR_PROJECT_ID
gcloud compute instances list --project=YOUR_PROJECT_ID
gcloud compute routers nats list --router=flow-lab-router --region=us-central1 --project=YOUR_PROJECT_ID
```

### Log-Volume Cost Notes

- Default Cloud Logging retention is **30 days** unless you configure custom retention or export logs via sinks.
- In **Shared VPC**, flow logs are written to the **host project**, not service projects.
- To control log volume in production, tune all four levers: longer `aggregation_interval` (up to `INTERVAL_15_MIN`), lower `flow_sampling` (secondary sampling rate), `EXCLUDE_ALL_METADATA` or `CUSTOM_METADATA`, and targeted CEL `filter_expr` expressions.
- Avoid overlapping organization, VPC network, and subnet configs on the same resources unless you intentionally want separate log streams — each config generates its own set of logs.
