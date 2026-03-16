########## General Variables
##########

variable "subscription_id" {
  description = "The subscription id to deploy resources"
  type        = string
}

variable "location" {
  description = "The location to provision the resources to"
  type        = string
  default     = "australiaeast"
}

variable "prefix" {
  description = "Prefix for all resource names"
  type        = string
  default     = "aifoundryv4"
}

variable "kvid" {
  description = "Key Vault ID for secrets"
  type        = string
}

########## VNet Configuration
##########

variable "vnetconfig" {
  description = "VNet address space configuration"
  type = object({
    hub_vnet_prefix   = string
    vm_vnet_prefix    = string
    aiapp_vnet_prefix = string
  })
  default = {
    hub_vnet_prefix   = "10.100.0.0/23"
    vm_vnet_prefix    = "10.10.10.0/23"
    aiapp_vnet_prefix = "10.10.20.0/23"
  }
}

########## Feature Toggles
##########

variable "fwprovision" {
  description = "Provision Azure Firewall"
  type        = bool
  default     = true
}

variable "vmdeploy" {
  description = "Deploy jump VM"
  type        = bool
  default     = true
}

variable "bastionprovision" {
  description = "Provision Azure Bastion"
  type        = bool
  default     = false
}

variable "fwsku" {
  description = "Azure Firewall SKU"
  type        = string
  default     = "Standard"
}

########## Admin Credentials
##########

variable "admin_username" {
  description = "Admin username for VMs"
  type        = string
  default     = "azureadmin"
}

variable "admin_password" {
  description = "Admin password for VMs (set via TF_VAR_admin_password)"
  type        = string
  sensitive   = true
  default     = null
}

########## DNS Zone Configuration
##########

variable "private_dns_zones" {
  description = "List of private DNS zones to create"
  type        = list(string)
  default = [
    "privatelink.cognitiveservices.azure.com",
    "privatelink.openai.azure.com",
    "privatelink.services.ai.azure.com",
    "privatelink.blob.core.windows.net",
    "privatelink.search.windows.net",
    "privatelink.documents.azure.com"
  ]
}
