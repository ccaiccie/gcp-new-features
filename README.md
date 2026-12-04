# GCP new features — Terraform practice labs

Companion Terraform labs for the [GCP new features](https://www.youtube.com/playlist?list=PLMJ6gO8q8Y0k) YouTube playlist from the Network Technician channel.

Each video has its own folder. Copy `terraform.tfvars.example` to `terraform.tfvars`, fill in your project IDs, then run `terraform init`, `terraform plan`, and `terraform apply` from that folder. Destroy the lab when you are finished.

## Labs

| Folder | Lesson | Video |
| --- | --- | --- |
| [2026-11-13-lumen](./2026-11-13-lumen) | Last-mile Cross-Cloud Interconnect with Lumen (preview) | [YouTube](https://youtu.be/dBONUA8W_Kg) |
| [2026-11-13-lb-sni-ipv6](./2026-11-13-lb-sni-ipv6) | Cloud Load Balancing: SNI routing with TLS routes and IPv6 frontends | [YouTube](https://youtu.be/_lG3L0Ufflo) |
| [2026-11-14-gke-cloud-service-mesh](./2026-11-14-gke-cloud-service-mesh) | Cloud Service Mesh on GKE | [YouTube](https://youtu.be/9rCOWzwU5PQ) |
| [2026-11-14-shared-vpc-host-service](./2026-11-14-shared-vpc-host-service) | Shared VPC: host project versus service project | |
| [2026-11-14-swp-agent-gateway](./2026-11-14-swp-agent-gateway) | Secure Web Proxy as an Agent Gateway (preview) | [YouTube](https://youtu.be/hUKBgFKsrkQ) |
| [2026-11-15-network-connectivity-center](./2026-11-15-network-connectivity-center) | Network Connectivity Center: hubs, spokes and topologies | |
| [2026-11-15-grpc-network-security](./2026-11-15-grpc-network-security) | gRPC for network and security engineers | |
| [2026-11-15-agent-gateway-private-mcp](./2026-11-15-agent-gateway-private-mcp) | Private MCP connectivity: Gemini Enterprise, Agent Gateway and PSC | |
| [2026-11-15-hierarchical-firewall-policies](./2026-11-15-hierarchical-firewall-policies) | Hierarchical firewall policies: org and folder enforcement | |
| [2026-11-16-cloud-nat-static-ips-ports](./2026-11-16-cloud-nat-static-ips-ports) | Cloud NAT: static IPs, port allocation, rules and logs | Upload pending |
| [2026-11-16-cloud-armor-cdn-edge](./2026-11-16-cloud-armor-cdn-edge) | Cloud Armor at the CDN edge: ASN, NTI and HTTP filters (preview) | Upload pending |
| [2026-11-17-connectivity-tests](./2026-11-17-connectivity-tests) | Connectivity Tests: trace a packet through your Google Cloud network | Upload pending |
| [2026-11-17-pq-tls-load-balancing](./2026-11-17-pq-tls-load-balancing) | Cloud Load Balancing: post-quantum TLS is on by default (Phase 2) | Upload pending |
| [2026-11-18-cloud-dns-routing-policies](./2026-11-18-cloud-dns-routing-policies) | Cloud DNS routing policies: weighted, geolocation and failover with health checks | [YouTube](https://youtu.be/FjYxSCbBCyU) |
| [2026-11-18-cross-cloud-interconnect-azure](./2026-11-18-cross-cloud-interconnect-azure) | Partner Cross-Cloud Interconnect for Microsoft Azure (preview) | [YouTube](https://youtu.be/9O2Am758ytg) |
| [2026-11-18-access-context-manager](./2026-11-18-access-context-manager) | Access Context Manager: access levels for IAP and VPC Service Controls | [YouTube](https://youtu.be/WQh3ebMoIVM) |
| [2026-11-18-apigee](./2026-11-18-apigee) | Apigee API management: proxies, environment groups, VPC peering and PSC | [YouTube](https://youtu.be/DdyAT7te58E) |
| [2026-11-19-cloud-run-direct-vpc-egress](./2026-11-19-cloud-run-direct-vpc-egress) | Cloud Run networking: Direct VPC egress versus Serverless VPC Access connectors | Upload pending |
| [2026-11-19-ipv6-only-gke](./2026-11-19-ipv6-only-gke) | Single-stack IPv6 on GKE for AI/ML workloads: DNS64 and NAT64 (preview) | [YouTube](https://youtu.be/WWFMvG_CYtc) |
| [2026-11-19-envoy-agentic-stack](./2026-11-19-envoy-agentic-stack) | The Envoy agentic stack: routing models, tokens and MCP | Upload pending |
| [2026-11-20-gke-dataplane-v2-migration](./2026-11-20-gke-dataplane-v2-migration) | In-place migration to GKE Dataplane V2: preflight, rollout and rollback (preview) | [YouTube](https://youtu.be/ErmFXqzdoqw) |
| [2026-11-21-lb-frontend-mtls](./2026-11-21-lb-frontend-mtls) | Frontend mTLS on Application Load Balancers: trust configs, validation modes and headers | Upload pending |
| [2026-11-21-unified-access-policies](./2026-11-21-unified-access-policies) | Unified Access Policies in Cloud IAM: allow and deny rules in one reusable policy (preview) | [YouTube](https://youtu.be/xP9zX0clulU) |
| [2026-11-22-ngfw-advanced-malware-sandbox](./2026-11-22-ngfw-advanced-malware-sandbox) | Cloud NGFW Advanced malware sandbox (WildFire): inline ML, behavioral sandboxing, limits and a Terraform lab (GA) | [YouTube](https://youtu.be/OnZ6Awdec64) |
| [2026-11-25-ipv6-only-lb-backends](./2026-11-25-ipv6-only-lb-backends) | Cloud Load Balancing: IPv6-only backends for Application and proxy Network Load Balancers (preview) | [YouTube](https://youtu.be/dS1X0TqmDWQ) |
| [2026-11-25-iap-tcp-forwarding](./2026-11-25-iap-tcp-forwarding) | Google Cloud Identity-Aware Proxy and IAP TCP forwarding | Upload pending |
| [2026-11-25-private-google-access-vs-psc](./2026-11-25-private-google-access-vs-psc) | Private Google Access vs Private Service Connect for Google APIs | Upload pending |
| [2026-11-26-cloud-armor-cel-adaptive-protection](./2026-11-26-cloud-armor-cel-adaptive-protection) | Google Cloud Armor custom CEL body and parameter rules plus Adaptive Protection | Upload pending |
| [2026-11-26-gcp-ha-vpn-cloud-router-bgp](./2026-11-26-gcp-ha-vpn-cloud-router-bgp) | Google Cloud HA VPN and Cloud Router BGP | Upload pending |
| [2026-11-26-cloud-ngfw-url-filtering](./2026-11-26-cloud-ngfw-url-filtering) | Cloud NGFW URL filtering (domain and SNI) | Upload pending |
| [2026-11-26-cloud-ngfw-internal-alb-proxy-nlb](./2026-11-26-cloud-ngfw-internal-alb-proxy-nlb) | Cloud NGFW protecting internal Application and proxy Network Load Balancers | Upload pending |
| [2026-11-26-gcp-lb-authz-deny-by-default](./2026-11-26-gcp-lb-authz-deny-by-default) | Cloud Load Balancing DENY_BY_DEFAULT authorization policies | Upload pending |
| [2026-11-26-gcp-psc-producer-consumer](./2026-11-26-gcp-psc-producer-consumer) | Google Cloud Private Service Connect producer published service to consumer endpoint | Upload pending |
| [2026-11-26-gcp-vpc-sc-ingress-egress](./2026-11-26-gcp-vpc-sc-ingress-egress) | GCP VPC Service Controls ingress and egress policies, dry-run mode, and Violation Analyzer | Upload pending |
| [2026-11-26-gcp-certificate-manager-maps](./2026-11-26-gcp-certificate-manager-maps) | Google Cloud Certificate Manager and certificate maps on Application Load Balancers | Upload pending |
| [2026-11-26-gcp-nic-firewall-insights-network-analyzer](./2026-11-26-gcp-nic-firewall-insights-network-analyzer) | Google Cloud Network Intelligence Center Firewall Insights and Network Analyzer | Upload pending |
| [2026-11-27-gcp-vpc-flow-logs-connection-drop-logging](./2026-11-27-gcp-vpc-flow-logs-connection-drop-logging) | Google Cloud VPC Flow Logs: Network Management API configs, TCP connection logging, dropped-traffic records and Cloud NAT drop reasons with a Terraform lab | [YouTube](https://youtu.be/qLsPyPOphtA) |
| [2026-11-28-gcp-cloud-run-ambient-express-links](./2026-11-28-gcp-cloud-run-ambient-express-links) | Google Cloud Run ambient networking and express links (Preview): managed Envoy sidecar, automatic OIDC ID tokens, and a Terraform plus gcloud beta lab | [YouTube](https://youtu.be/Dywr1bXPCg4) |
| [2026-11-27-gcp-gke-clusternetworkpolicy](./2026-11-27-gcp-gke-clusternetworkpolicy) | GKE ClusterNetworkPolicy (Preview, alpha): cluster-wide Admin and Baseline network guardrails for pod-to-pod and egress traffic with a Terraform and gcloud lab | [YouTube](https://youtu.be/_B1hp1kGLMg) |
| [2026-11-28-gcp-cloud-ngfw-policy-objects](./2026-11-28-gcp-cloud-ngfw-policy-objects) | Google Cloud NGFW firewall policy rule objects: FQDN, geolocation, Threat Intelligence and address groups, with an opt-in Terraform lab | Upload pending |
| [2026-11-28-gcp-cloud-armor-rate-limiting](./2026-11-28-gcp-cloud-armor-rate-limiting) | Google Cloud Armor Rate Limiting and Ban Rules: Throttle, Preview Mode, Logs and Terraform Lab | Upload pending |
| [2026-11-28-gcp-cloud-dns-policy-rules](./2026-11-28-gcp-cloud-dns-policy-rules) | Google Cloud DNS response policies and rules: local-data, bypass, official limits, and an opt-in Terraform lab | Upload pending |
| [2026-11-28-gcp-cloud-dns-armor](2026-11-28-gcp-cloud-dns-armor) | Google Cloud DNS Armor Explained: Architecture, Scope, Pricing and Safe Terraform Lab | Upload pending |
| [2026-11-28-gcp-cloud-ids](./2026-11-28-gcp-cloud-ids) | Google Cloud IDS: architecture, capacity, pricing, logging, and an opt-in Terraform lab | Upload pending |
| [2026-11-28-gcp-cloud-ngfw-tls-inspection](./2026-11-28-gcp-cloud-ngfw-tls-inspection) | Google Cloud NGFW TLS inspection: architecture, policies, official limits, pricing, and an opt-in Terraform lab | Upload pending |
| [2026-11-28-gcp-cloud-armor-preconfigured-waf](./2026-11-28-gcp-cloud-armor-preconfigured-waf) | Google Cloud Armor preconfigured WAF rules: OWASP CRS versions, sensitivity, signature exclusions, pricing, and an opt-in Terraform lab | Upload pending |
| [2026-11-29-gcp-service-connection-policy](./2026-11-29-gcp-service-connection-policy) | Google Cloud Service Connection Policies Explained: Automated PSC, Limits, Pricing and Terraform Lab | Upload pending |
| [2026-11-29-gcp-psc-backends](./2026-11-29-gcp-psc-backends) | Google Cloud Private Service Connect Backends: Load Balancer Policy, Failover, Pricing and Lab | Upload pending |
| [2026-11-29-gcp-psc-interfaces](./2026-11-29-gcp-psc-interfaces) | Google Cloud Private Service Connect Interfaces Explained: Network Attachments, Routing and Lab | Upload pending |
| [2026-11-29-gcp-hybrid-neg](./2026-11-29-gcp-hybrid-neg) | Google Cloud Hybrid Connectivity NEGs Explained: Routing, Health Checks, Pricing & Terraform Lab | Upload pending |
| [2026-11-29-gcp-service-extensions](./2026-11-29-gcp-service-extensions) | Google Cloud Service Extensions: Edge, Route, Authz & Traffic Extensions + Terraform Lab | Upload pending |
| [2026-11-29-gcp-protocol-forwarding](./2026-11-29-gcp-protocol-forwarding) | Google Cloud Protocol Forwarding Explained: Target Instances, Protocols, Pricing & Terraform Lab | Upload pending |
| [2026-11-29-gcp-gke-granular-nat](./2026-11-29-gcp-gke-granular-nat) | GKE Granular NAT (Preview): Per-Namespace Cloud NAT Egress IPs, Link-Local SNAT & Lab | Upload pending |
| [2026-11-29-gcp-cloud-dns-peering](./2026-11-29-gcp-cloud-dns-peering) | Google Cloud DNS Peering: Consumer & Producer Zones, Limits, Pricing & Terraform Lab | [YouTube](https://youtu.be/NG-NYzu_Y8Y) |
| [2026-11-29-gcp-cloud-nat-dynamic-port-allocation](./2026-11-29-gcp-cloud-nat-dynamic-port-allocation) | Cloud NAT Dynamic Port Allocation vs Endpoint-Independent Mapping: Defaults, Tradeoffs & Safe Lab | [YouTube](https://youtu.be/EOh0nIuqtD4) |
| [2026-11-29-gcp-cloud-router-bfd](./2026-11-29-gcp-cloud-router-bfd) | Google Cloud Router BFD: Interconnect Failover, Timers, Limits & Safe Terraform Lab | [YouTube](https://youtu.be/3UYQW0XUCxI) |
| [2026-11-29-gcp-firewall-rules-logging](./2026-11-29-gcp-firewall-rules-logging) | Google Cloud Firewall Rules Logging: Allow vs Deny, Metadata, Limits & Safe Lab | [YouTube](https://youtu.be/HEVaEq3QGF4) |
| [2026-11-30-gcp-internal-ranges](./2026-11-30-gcp-internal-ranges) | Google Cloud Internal Ranges: VPC IPAM Reservations, Peering & Safe Lab | [YouTube](https://youtu.be/XnTqFthzs-w) |
| [2026-11-30-gcp-router-advertised-routes](./2026-11-30-gcp-router-advertised-routes) | Google Cloud Router Custom Advertised Routes: IP Ranges, Priorities & Safe Terraform Lab | [YouTube](https://youtu.be/HeKqnG87vXs) |
| [2026-11-30-gcp-hybrid-subnets](./2026-11-30-gcp-hybrid-subnets) | Google Cloud Hybrid Subnets: On-Prem Ranges in VPC and Safe Lab | [YouTube](https://youtu.be/mKdbKo1n8aY) |
| [2026-11-30-gcp-alias-ip-ranges](./2026-11-30-gcp-alias-ip-ranges) | Google Cloud Alias IP Ranges: Secondary Addresses and Safe Lab | [YouTube](https://youtu.be/S5-kGL31g_Y) |
| [2026-11-30-gcp-dns-forwarding-zones](./2026-11-30-gcp-dns-forwarding-zones) | Google Cloud DNS Forwarding Zones: On-Prem Name Servers and Safe Lab | [YouTube](https://youtu.be/-4RApKrUnMA) |
| [2026-11-30-gcp-proxy-only-subnets](./2026-11-30-gcp-proxy-only-subnets) | Google Cloud Proxy-Only Subnets: Envoy Load Balancers and Safe Lab | |
| [2026-12-01-gcp-agent-governance-gke](./2026-12-01-gcp-agent-governance-gke) | GKE Agent Governance: Agent Gateway, Policies, Model Armor and Safe Lab | |
| [2026-12-01-gcp-gke-gateway-api](./2026-12-01-gcp-gke-gateway-api) | GKE Gateway API: GatewayClasses, HTTPRoutes and Safe Lab | |
| [2026-12-01-gcp-service-directory](./2026-12-01-gcp-service-directory) | Google Cloud Service Directory: Registration, DNS and Safe Lab | |
| [2026-12-01-gcp-cloud-nat-logging](./2026-12-01-gcp-cloud-nat-logging) | Cloud NAT Logging: Metrics, Log Fields, Filters and Safe Lab | |
| [2026-12-01-gcp-internet-negs](./2026-12-01-gcp-internet-negs) | Cloud Internet NEGs: External Backends, Limits and Safe Lab | |
| [2026-12-01-gcp-private-services-access](./2026-12-01-gcp-private-services-access) | Cloud Private Services Access: Allocated Ranges, Peering and Safe Lab | |
| 2026-12-01-gcp-serverless-vpc-access | Serverless VPC Access connectors, dedicated /28 subnets, egress, and a safe-by-default Terraform plus gcloud lab |
| [2026-12-01-gcp-cloud-dns-dnssec](./2026-12-01-gcp-cloud-dns-dnssec) | Cloud DNS DNSSEC: Keys, Signing and Safe Lab | |
| [2026-12-01-gcp-interconnect-vlan-attachments](./2026-12-01-gcp-interconnect-vlan-attachments) | Cloud Interconnect VLAN Attachments: Dedicated Links and Safe Lab | |
| [2026-12-01-gcp-network-service-tiers](./2026-12-01-gcp-network-service-tiers) | Cloud Network Service Tiers: Premium, Standard and Safe Lab | |
| [2026-12-02-gcp-zonal-negs](./2026-12-02-gcp-zonal-negs) | Cloud Zonal NEGs: GCE Endpoints, Limits and Safe Lab | |
| [2026-12-02-gcp-health-check-logging](./2026-12-02-gcp-health-check-logging) | Cloud Health Check Logging: Fields, Filters and Safe Lab | |
| [2026-12-02-gcp-vpc-network-profiles](./2026-12-02-gcp-vpc-network-profiles) | Cloud VPC Network Profiles: RDMA, Limits and Safe Lab | |
| [2026-12-02-gcp-ssl-policies](./2026-12-02-gcp-ssl-policies) | Google Cloud SSL Policies: Profiles, TLS and Safe Lab | |
| [2026-12-03-gcp-ha-controllers](./2026-12-03-gcp-ha-controllers) | Compute Engine HA Controllers: Single-VM Failover & Safe Lab | |
| [2026-12-03-gcp-cloud-nat-rules](./2026-12-03-gcp-cloud-nat-rules) | Cloud NAT Rules: Source, Destination, and Safe Lab | |
| [2026-12-03-gcp-policy-based-routes](./2026-12-03-gcp-policy-based-routes) | GCP Policy-Based Routes: Filters, Priority, and Safe Lab | |
| [2026-12-03-gcp-packet-mirroring](./2026-12-03-gcp-packet-mirroring) | GCP Packet Mirroring: Policies, Collectors, and Safe Lab | |
| [2026-12-03-gcp-connection-draining](./2026-12-03-gcp-connection-draining) | GCP Connection Draining: Timeouts, Backends, and Safe Lab | |
| [2026-12-04-gcp-post-quantum-readiness](./2026-12-04-gcp-post-quantum-readiness) | GCP Post-Quantum Readiness: CBOM, Cloud KMS, and Safe Lab | |
| [2026-12-03-gcp-backend-buckets](./2026-12-03-gcp-backend-buckets) | GCP Backend Buckets: Cloud Storage Frontends and Safe Lab | |
| [2026-12-04-gcp-cloud-armor-network-ddos](./2026-12-04-gcp-cloud-armor-network-ddos) | Cloud Armor Network DDoS Protection and Edge Policies: Safe Lab | |
| [2026-12-04-gcp-interconnect-macsec](./2026-12-04-gcp-interconnect-macsec) | Cloud Interconnect MACsec: Layer 2 Encryption, Keys, and Safe Lab | |
| [2026-12-04-gcp-cloud-armor-bot-management](./2026-12-04-gcp-cloud-armor-bot-management) | Cloud Armor Bot Management: reCAPTCHA Challenges, Tokens and Safe Lab | |
| [2026-12-04-gcp-network-org-policy-constraints](./2026-12-04-gcp-network-org-policy-constraints) | GCP Organization Policy for Networking: Network Constraints, Dry Run and Safe Lab | |
