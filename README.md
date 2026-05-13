# Azure AI Foundry with Bring Your Own VNet (BYOV) - Hub-Spoke Architecture

> **A production-ready Terraform template for deploying Azure AI Foundry in a secure, enterprise-grade hub-spoke network topology with Azure Firewall, private endpoints, and comprehensive monitoring.**

![Azure](https://img.shields.io/badge/Azure-0089D6?style=flat&logo=microsoft-azure&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=flat&logo=terraform&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green.svg)

---

## 📋 Table of Contents

- [Overview](#-overview)
- [Architecture](#-architecture)
- [Prerequisites](#-prerequisites)
- [Quick Start](#-quick-start)
- [Configuration](#-configuration)
- [Resources Deployed](#-resources-deployed)
- [Network Design](#-network-design)
- [Security Features](#-security-features)
- [Monitoring & Diagnostics](#-monitoring--diagnostics)
- [Customization](#-customization)
- [Troubleshooting](#-troubleshooting)
- [Cost Considerations](#-cost-considerations)
- [Contributing](#-contributing)

---

## 🎯 Overview

This Terraform template deploys **Azure AI Foundry** (formerly Azure AI Studio) with a **Bring Your Own Virtual Network (BYOV)** configuration. It implements a hub-spoke network architecture that provides:

- **Network Isolation**: All AI services are deployed within your private virtual network
- **Centralized Security**: Azure Firewall controls all egress traffic
- **Private Connectivity**: Private endpoints ensure traffic never traverses the public internet
- **Enterprise Governance**: Comprehensive logging and monitoring for compliance

### What is Azure AI Foundry?

Azure AI Foundry is Microsoft's unified platform for building generative AI applications. It provides:

- A collaborative workspace for AI development
- Access to Azure AI models (GPT-5.1, GPT-4o, GPT-4, etc.)
- Integration with Azure AI Search for RAG patterns
- Agent capabilities for building AI assistants
- Built-in prompt flow for orchestration

### Why BYOV?

Bring Your Own VNet allows you to:

1. **Meet Compliance Requirements**: Keep all AI workloads within your controlled network boundary
2. **Integrate with Existing Infrastructure**: Connect to on-premises networks via ExpressRoute or VPN
3. **Apply Corporate Security Policies**: Use your existing firewall rules and network security groups
4. **Enable Private Model Endpoints**: Access AI models without public internet exposure

---

## 🏗 Architecture

```
                                    ┌─────────────────────────────────────────────────────────────┐
                                    │                         INTERNET                            │
                                    └─────────────────────────────┬───────────────────────────────┘
                                                                  │
                                                                  ▼
┌─────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                              HUB VNET                                                    │
│                                           10.100.0.0/23                                                  │
│  ┌─────────────────────────────────────────────────────────────────────────────────────────────────┐   │
│  │                                                                                                  │   │
│  │   ┌──────────────────────┐    ┌──────────────────────┐    ┌──────────────────────┐              │   │
│  │   │  AzureFirewallSubnet │    │  AzureBastionSubnet  │    │    GatewaySubnet     │              │   │
│  │   │    10.100.0.0/26     │    │    10.100.0.64/26    │    │   10.100.0.128/26    │              │   │
│  │   │                      │    │                      │    │                      │              │   │
│  │   │  ┌──────────────┐    │    │   (Future Bastion)   │    │   (Future Gateway)   │              │   │
│  │   │  │Azure Firewall│    │    │                      │    │                      │              │   │
│  │   │  │  + Policy    │    │    │                      │    │                      │              │   │
│  │   │  └──────────────┘    │    │                      │    │                      │              │   │
│  │   └──────────────────────┘    └──────────────────────┘    └──────────────────────┘              │   │
│  │                                                                                                  │   │
│  └─────────────────────────────────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────────────────────────────────┘
          │                                                                            │
          │ VNet Peering                                                               │ VNet Peering
          ▼                                                                            ▼
┌─────────────────────────────────┐                              ┌─────────────────────────────────────────┐
│        SPOKE 1: VM VNET         │                              │          SPOKE 2: AI APP VNET           │
│         10.10.10.0/23           │                              │            10.10.20.0/23                │
│  ┌───────────────────────────┐  │                              │  ┌─────────────────────────────────┐   │
│  │       VM Subnet           │  │                              │  │         PE Subnet               │   │
│  │      10.10.10.0/26        │  │                              │  │       10.10.20.0/26             │   │
│  │                           │  │                              │  │                                 │   │
│  │   ┌─────────────────┐     │  │                              │  │  ┌─────────┐ ┌─────────┐       │   │
│  │   │  Windows Jump   │     │  │                              │  │  │ Storage │ │CosmosDB │       │   │
│  │   │      Box        │     │  │                              │  │  │   PE    │ │   PE    │       │   │
│  │   │  (jumpbox1)     │     │  │                              │  │  └─────────┘ └─────────┘       │   │
│  │   └─────────────────┘     │  │                              │  │  ┌─────────┐ ┌─────────┐       │   │
│  │                           │  │                              │  │  │AI Search│ │   AI    │       │   │
│  └───────────────────────────┘  │                              │  │  │   PE    │ │Foundry PE│      │   │
│                                 │                              │  │  └─────────┘ └─────────┘       │   │
└─────────────────────────────────┘                              │  └─────────────────────────────────┘   │
                                                                 │  ┌─────────────────────────────────┐   │
                                                                 │  │       Agents Subnet             │   │
                                                                 │  │      10.10.20.64/26             │   │
                                                                 │  │                                 │   │
                                                                 │  │   Delegated to:                 │   │
                                                                 │  │   Microsoft.App/environments    │   │
                                                                 │  │                                 │   │
                                                                 │  │   (AI Foundry Agent Runtime)    │   │
                                                                 │  └─────────────────────────────────┘   │
                                                                 └─────────────────────────────────────────┘
                                                                                    │
                                                                                    ▼
                                                                 ┌─────────────────────────────────────────┐
                                                                 │          PRIVATE DNS ZONES              │
                                                                 │  ┌─────────────────────────────────┐   │
                                                                 │  │ • privatelink.blob.core...      │   │
                                                                 │  │ • privatelink.documents.azure..  │   │
                                                                 │  │ • privatelink.search.windows..  │   │
                                                                 │  │ • privatelink.cognitiveservices.│   │
                                                                 │  │ • privatelink.openai.azure.com  │   │
                                                                 │  │ • privatelink.services.ai.azure.│   │
                                                                 │  └─────────────────────────────────┘   │
                                                                 └─────────────────────────────────────────┘
```

### Architecture Components

| Component | Purpose |
|-----------|---------|
| **Hub VNet** | Central network hub with Azure Firewall for egress control |
| **VM Spoke** | Management spoke containing Windows jump box for administration |
| **AI App Spoke** | Application spoke hosting AI Foundry and all private endpoints |
| **Azure Firewall** | Centralized egress filtering with application and network rules |
| **Private Endpoints** | Secure private connectivity to all PaaS services |
| **Private DNS Zones** | Name resolution for private endpoints |

---

## ✅ Prerequisites

Before deploying this template, ensure you have:

### Tools
- [Terraform](https://www.terraform.io/downloads) >= 1.3.0
- [Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli) >= 2.50.0
- Git

### Azure Requirements
- An active Azure subscription with Owner or Contributor access
- Sufficient quota for:
  - Azure Firewall (1 instance)
  - Virtual Machines (Standard_B4ms)
  - Azure AI (GPT-5.1 for agentic workloads)
  - CosmosDB, Storage, AI Search
- A pre-existing Key Vault containing the VM admin password as a secret

### Permissions
- `Microsoft.Authorization/roleAssignments/write` for RBAC assignments
- `Microsoft.Network/virtualNetworks/write` for VNet creation
- `Microsoft.CognitiveServices/accounts/write` for AI Foundry

---

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/<your-org>/<your-repo>.git
cd nterraform/aifoundrybyov2
```

### 2. Configure Variables

Create a `terraform.tfvars` file or modify the existing one:

```hcl
# Required Settings
subscription_id     = "your-subscription-id"
location            = "australiaeast"
prefix              = "aifoundryv2"

# Key Vault for Secrets
keyvault_name       = "your-keyvault-name"
keyvault_rg         = "your-keyvault-resource-group"
admin_password_secret_name = "vm-admin-password"

# Optional: Disable components
vmdeploy            = true   # Set to false to skip jump box
fwdeploy            = true   # Set to false to skip Azure Firewall
deploy_gpt4o        = true   # Set to false to skip model deployment
```

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Review the Plan

```bash
terraform plan -out=tfplan
```

### 5. Deploy

```bash
terraform apply tfplan
```

The deployment takes approximately **15-25 minutes** due to Azure Firewall and CosmosDB provisioning times.

### 6. Access the Environment

After deployment, connect to the jump box via Azure Bastion (if deployed) or configure a VPN/ExpressRoute connection to access the private AI Foundry portal.

---

## ⚙️ Configuration

### Required Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `subscription_id` | Azure subscription ID | - |
| `location` | Azure region for deployment | `australiaeast` |
| `prefix` | Prefix for all resource names | `aifoundryv2` |
| `keyvault_name` | Name of existing Key Vault | - |
| `keyvault_rg` | Resource group of Key Vault | - |

### Optional Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `vmdeploy` | Deploy Windows jump box | `true` |
| `fwdeploy` | Deploy Azure Firewall | `true` |
| `deploy_gpt4o` | Deploy GPT-4o model | `true` |
| `admin_username` | VM admin username | `azureadmin` |
| `hub_vnet_cidr` | Hub VNet address space | `10.100.0.0/23` |
| `vm_vnet_cidr` | VM spoke address space | `10.10.10.0/23` |
| `aiapp_vnet_cidr` | AI App spoke address space | `10.10.20.0/23` |

### Network Configuration

The template uses calculated subnets based on the VNet CIDR blocks:

```hcl
# Hub VNet (10.100.0.0/23)
AzureFirewallSubnet = 10.100.0.0/26    # Required name for Azure Firewall
AzureBastionSubnet  = 10.100.0.64/26   # Required name for Azure Bastion
GatewaySubnet       = 10.100.0.128/26  # Required name for VPN/ER Gateway

# VM Spoke (10.10.10.0/23)
VM Subnet           = 10.10.10.0/26

# AI App Spoke (10.10.20.0/23)
PE Subnet           = 10.10.20.0/26    # Private Endpoints
Agents Subnet       = 10.10.20.64/26   # AI Foundry Agents (delegated)
```

---

## 📦 Resources Deployed

This template deploys **89 Azure resources** organized into the following categories:

### Networking (25 resources)
- 3 Virtual Networks (Hub, VM Spoke, AI App Spoke)
- 6 Subnets with appropriate configurations
- 4 VNet Peerings (bidirectional between hub and spokes)
- 1 Azure Firewall with Premium SKU
- 1 Firewall Policy with rule collections
- 1 Public IP for Azure Firewall
- 1 Route Table with default route through firewall
- 1 Network Security Group for VM subnet

### Private DNS (18 resources)
- 6 Private DNS Zones:
  - `privatelink.blob.core.windows.net`
  - `privatelink.documents.azure.com`
  - `privatelink.search.windows.net`
  - `privatelink.cognitiveservices.azure.com`
  - `privatelink.openai.azure.com`
  - `privatelink.services.ai.azure.com`
- 12 VNet Links (each zone linked to all 3 VNets)

### AI Services (8 resources)
- 1 Azure AI Foundry Hub (AI Services account)
- 1 Azure AI Foundry Project
- 1 AI Foundry Capability Host (for agent network injection)
- 1 GPT-5.1 Global Standard Model Deployment
- 3 AI Foundry Connections (Storage, CosmosDB, AI Search)
- 1 Managed Identity for AI Foundry

### Data Services (4 resources)
- 1 Storage Account (for AI Foundry artifacts)
- 1 CosmosDB Account (for agent state)
- 1 Azure AI Search Service (for RAG patterns)
- 1 Log Analytics Workspace

### Private Endpoints (8 resources)
- 4 Private Endpoints (Storage, CosmosDB, AI Search, AI Foundry)
- 4 Private DNS Zone Groups

### Compute (4 resources)
- 1 Windows Server 2022 VM (jump box)
- 1 Network Interface
- 1 Managed Disk
- 1 Boot Diagnostics configuration

### Identity & Access (8 resources)
- 4 Role Assignments (Contributor, Storage Blob Data Contributor, etc.)
- 4 System-assigned Managed Identities

### Monitoring (24 resources)
- 25 Diagnostic Settings (logs and metrics for all resources, incl. AI Foundry account **and** project)

---

## 🔒 Security Features

### Network Security

1. **Azure Firewall**: All egress traffic is forced through Azure Firewall via UDR
   - Application Rules: Allow HTTP/HTTPS to any FQDN
   - Network Rules: Allow RFC1918 private traffic only

2. **Private Endpoints**: All PaaS services are accessed via private endpoints
   - No public IP addresses on AI services
   - Traffic stays within the Azure backbone

3. **Network Segmentation**: Hub-spoke topology isolates workloads
   - Management VMs in separate spoke
   - AI services in dedicated spoke

### Identity Security

1. **Managed Identities**: All service-to-service authentication uses managed identities
2. **RBAC**: Fine-grained role assignments following least-privilege principle
3. **Key Vault Integration**: Secrets stored securely in Azure Key Vault

### Data Security

1. **Encryption at Rest**: All services use Azure-managed encryption keys
2. **Encryption in Transit**: TLS 1.2+ enforced for all connections
3. **Private DNS**: Name resolution contained within private networks

---

## 📊 Monitoring & Diagnostics

All deployed resources send diagnostic data to:

1. **Log Analytics Workspace**: For real-time analysis and alerting
2. **Storage Account**: For long-term retention and compliance

### Enabled Diagnostics

| Resource Type | Logs | Metrics |
|--------------|------|---------|
| Virtual Networks | Flow logs, peering events | Bytes in/out |
| Azure Firewall | Application rules, Network rules, DNS | Throughput, health |
| NSGs | Flow logs, rule hits | - |
| AI Foundry Account | RequestResponse, Audit, Trace | Requests, latency, tokens |
| AI Foundry Project | RequestResponse, Audit, Trace, Agents | Requests, latency, tokens |
| Storage Account | Read/write operations | Capacity, transactions |
| CosmosDB | Query performance, requests | RU consumption |
| AI Search | Operations, indexing | Query latency |

### Sample Queries

```kusto
// Azure Firewall denied traffic
AzureDiagnostics
| where ResourceType == "AZUREFIREWALLS"
| where msg_s contains "Deny"
| project TimeGenerated, msg_s

// AI Foundry requests
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.COGNITIVESERVICES"
| summarize count() by bin(TimeGenerated, 1h), OperationName
```

---

## 🔧 Customization

### Adding More Spokes

To add additional spoke VNets, modify `networking.tf`:

```hcl
resource "azurerm_virtual_network" "new_spoke" {
  name                = "${var.prefix}-vnet-newspoke-${random_string.random.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.10.30.0/23"]
}

# Add peering to hub
resource "azurerm_virtual_network_peering" "new_spoke_to_hub" {
  name                      = "newspoke-to-hub"
  resource_group_name       = azurerm_resource_group.rg.name
  virtual_network_name      = azurerm_virtual_network.new_spoke.name
  remote_virtual_network_id = azurerm_virtual_network.hub_vnet.id
  allow_forwarded_traffic   = true
}
```

### Deploying Additional Models

To deploy additional AI models, add to `foundry.tf`:

```hcl
resource "azurerm_cognitive_deployment" "gpt_51" {
  name                 = "gpt-51"
  cognitive_account_id = azapi_resource.ai_foundry.id
  
  model {
    format  = "OpenAI"
    name    = "gpt-5.1"
    version = "2025-11-13"
  }
  
  sku {
    name     = "GlobalStandard"
    capacity = 10
  }
}
```

> **Note:** GPT-5.1 requires registration for access. Apply at [aka.ms/oai/gpt5access](https://aka.ms/oai/gpt5access).

### Enabling Azure Bastion

Uncomment the Bastion resources in `firewall.tf` to enable secure RDP/SSH access without public IPs.

---

## 🐛 Troubleshooting

### Common Issues

#### 1. Quota Exceeded
```
Error: InsufficientQuota: This operation requires X new capacity
```
**Solution**: Request quota increase in Azure Portal > Subscriptions > Usage + quotas

#### 2. Private Endpoint DNS Resolution
```
Error: Could not resolve hostname
```
**Solution**: Ensure VNet links are properly configured for all private DNS zones

#### 3. Firewall Blocking Traffic
```
Error: Connection timed out
```
**Solution**: Check Azure Firewall logs and add appropriate application/network rules

#### 4. AI Foundry Network Injection Failed
```
Error: Subnet delegation failed
```
**Solution**: Ensure the agents subnet has no other resources and delegation is properly configured

### Debug Mode

Enable Terraform debug logging:

```bash
export TF_LOG=DEBUG
terraform apply
```

---

## 💰 Cost Considerations

### Estimated Monthly Costs (AUD)

| Resource | SKU | Estimated Cost |
|----------|-----|----------------|
| Azure Firewall | Premium | ~$1,200/month |
| Windows VM | Standard_B4ms | ~$180/month |
| CosmosDB | Serverless | ~$50-200/month |
| AI Search | Basic | ~$100/month |
| Storage Account | Standard | ~$20/month |
| Log Analytics | Pay-as-you-go | ~$50-100/month |
| AI Foundry | Pay-per-use | Variable |

**Total Base Cost**: ~$1,600-1,800/month (excluding AI model usage)

### Cost Optimization Tips

1. **Use Firewall Basic SKU** for non-production environments
2. **Scale down VM** to B2ms for light workloads
3. **Use auto-shutdown** for VMs in dev/test
4. **Set data retention policies** on Log Analytics

---

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Submit a pull request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 📚 References

- [Azure AI Foundry Documentation](https://learn.microsoft.com/azure/ai-studio/)
- [Azure Firewall Documentation](https://learn.microsoft.com/azure/firewall/)
- [Hub-Spoke Network Topology](https://learn.microsoft.com/azure/architecture/reference-architectures/hybrid-networking/hub-spoke)
- [Private Endpoints](https://learn.microsoft.com/azure/private-link/private-endpoint-overview)

---

**Built with ❤️ for enterprise AI deployments**
