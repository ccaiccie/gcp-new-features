#!/usr/bin/env bash
# Safe reference script for Google Cloud Private Service Connect (PSC) interfaces.
# Review every variable before running. Do not run blindly in production.
set -euo pipefail

CONSUMER_PROJECT="your-consumer-project-id"
PRODUCER_PROJECT="your-producer-project-id"
REGION="us-central1"
ZONE="us-central1-a"

CONSUMER_VPC="psc-lab-consumer-vpc"
CONSUMER_SUBNET="psc-lab-consumer-subnet"
ATTACHMENT_NAME="psc-lab-network-attachment"

PRODUCER_VPC="psc-lab-producer-vpc"
PRODUCER_SUBNET="psc-lab-producer-subnet"
PRODUCER_VM="psc-lab-producer-vm"

echo "=== 1. Create consumer network attachment (ACCEPT_MANUAL + producer accept list) ==="
gcloud compute network-attachments create "${ATTACHMENT_NAME}" \
  --project="${CONSUMER_PROJECT}" \
  --region="${REGION}" \
  --subnets="${CONSUMER_SUBNET}" \
  --connection-preference=ACCEPT_MANUAL \
  --producer-accept-list="${PRODUCER_PROJECT}"

ATTACHMENT_URI="projects/${CONSUMER_PROJECT}/regions/${REGION}/networkAttachments/${ATTACHMENT_NAME}"

echo "=== 2. Create producer VM with nic0 on producer subnet + virtual PSC interface (nic1) ==="
gcloud compute instances create "${PRODUCER_VM}" \
  --project="${PRODUCER_PROJECT}" \
  --zone="${ZONE}" \
  --machine-type=e2-medium \
  --image-project=debian-cloud \
  --image-family=debian-12 \
  --network-interface="subnet=${PRODUCER_SUBNET},no-address" \
  --network-interface="network-attachment=${ATTACHMENT_URI},stack-type=IPV4_ONLY"

echo "=== 3. Optional: Add or delete a Dynamic PSC interface on an existing Linux VM ==="
cat <<'EOF'
# Add a dynamic PSC interface (VLAN ID 2-255) without restarting the VM:
gcloud compute instances network-interfaces add psc-lab-producer-vm \
  --zone=us-central1-a \
  --vlan=10 \
  --parent-nic-name=nic0 \
  --network-attachment=projects/CONSUMER_PROJECT/regions/us-central1/networkAttachments/SECOND_ATTACHMENT

# Delete a dynamic PSC interface independently of the VM:
gcloud compute instances network-interfaces delete psc-lab-producer-vm \
  --zone=us-central1-a \
  --network-interface=nic0.10
EOF

echo "=== 4. Describe VM and verify interface name and consumer IP ==="
gcloud compute instances describe "${PRODUCER_VM}" \
  --project="${PRODUCER_PROJECT}" \
  --zone="${ZONE}" \
  --format="yaml(networkInterfaces)"

echo "=== 5. Guest OS routing & iptables commands (run INSIDE the producer VM) ==="
cat <<'EOF'
# 1) Find guest OS interface name (e.g., ens5 for virtual, gcp.ens5.10 for dynamic):
ip address

# 2) Query metadata server for the PSC interface default gateway (virtual nic1):
curl http://metadata.google.internal/computeMetadata/v1/instance/network-interfaces/1/gateway \
  -H "Metadata-Flavor: Google" && echo

# 3) Add route to consumer subnet through the PSC interface gateway:
sudo ip route add 10.20.0.0/24 via <GATEWAY_IP> dev <OS_INTERFACE_NAME>
sudo ip route flush cache

# 4) Optional producer security: allow reply traffic, drop consumer-initiated ingress:
sudo iptables -A INPUT -m state --state RELATED,ESTABLISHED -j ACCEPT -i <OS_INTERFACE_NAME>
sudo iptables -A INPUT -j DROP -i <OS_INTERFACE_NAME>
EOF

echo "=== 6. Cleanup / Teardown ==="
cat <<EOF
gcloud compute instances delete "${PRODUCER_VM}" --project="${PRODUCER_PROJECT}" --zone="${ZONE}" --quiet
gcloud compute network-attachments delete "${ATTACHMENT_NAME}" --project="${CONSUMER_PROJECT}" --region="${REGION}" --quiet
EOF
