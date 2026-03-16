# Azure Subscription
subscription_id = "<your-subscription-id>"

# Location
location = "australiaeast"

# Naming prefix
prefix = "aifoundryv4"

# Key Vault for VM admin password (optional — set TF_VAR_admin_password instead)
kvid = "<your-keyvault-resource-id>"

# VNet Configuration - Hub and 2 Spoke VNets
vnetconfig = {
  hub_vnet_prefix   = "10.100.0.0/23"   # Hub VNet with Azure Firewall
  vm_vnet_prefix    = "10.10.10.0/23"   # Spoke 1: VM VNet for jump box
  aiapp_vnet_prefix = "10.10.20.0/23"   # Spoke 2: AI App VNet with PE and Agents subnets
}

# Feature flags
fwprovision      = true
vmdeploy         = true
bastionprovision = true
fwsku            = "Basic"

# Admin credentials
admin_username = "azureadmin"
# Set admin_password via: export TF_VAR_admin_password="YourPassword"
