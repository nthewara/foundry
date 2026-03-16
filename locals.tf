########## Random String for Unique Names
##########

resource "random_string" "random" {
  length  = 4
  lower   = true
  special = false
  numeric = false
  upper   = false
}

########## Key Vault Data Sources
##########

data "azurerm_key_vault_secret" "password" {
  count        = var.admin_password == null ? 1 : 0
  name         = "password"
  key_vault_id = var.kvid
}

########## Resource Group
##########

resource "azurerm_resource_group" "rg" {
  name     = "${var.prefix}-${random_string.random.result}"
  location = var.location
}

########## Locals
##########

locals {
  # Parse VNet prefixes for subnet calculations
  hub_octets   = split(".", split("/", var.vnetconfig.hub_vnet_prefix)[0])
  vm_octets    = split(".", split("/", var.vnetconfig.vm_vnet_prefix)[0])
  aiapp_octets = split(".", split("/", var.vnetconfig.aiapp_vnet_prefix)[0])

  hub_base   = "${local.hub_octets[0]}.${local.hub_octets[1]}.${local.hub_octets[2]}"
  vm_base    = "${local.vm_octets[0]}.${local.vm_octets[1]}.${local.vm_octets[2]}"
  aiapp_base = "${local.aiapp_octets[0]}.${local.aiapp_octets[1]}.${local.aiapp_octets[2]}"

  # Agent subnet is in second /24 of aiapp vnet
  aiapp_third_octet_base = tonumber(local.aiapp_octets[2])

  # Get password from variable or Key Vault
  admin_password = var.admin_password != null ? var.admin_password : data.azurerm_key_vault_secret.password[0].value
  
  # Project ID GUID for CosmosDB role assignments (from ai_foundry_project output)
  project_id_guid = "${substr(azapi_resource.ai_foundry_project.output.properties.internalId, 0, 8)}-${substr(azapi_resource.ai_foundry_project.output.properties.internalId, 8, 4)}-${substr(azapi_resource.ai_foundry_project.output.properties.internalId, 12, 4)}-${substr(azapi_resource.ai_foundry_project.output.properties.internalId, 16, 4)}-${substr(azapi_resource.ai_foundry_project.output.properties.internalId, 20, 12)}"
}
