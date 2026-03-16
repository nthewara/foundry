########## Resource Group
##########

output "resource_group_name" {
  description = "The name of the resource group"
  value       = azurerm_resource_group.rg.name
}

output "resource_group_id" {
  description = "The ID of the resource group"
  value       = azurerm_resource_group.rg.id
}

########## Networking
##########

output "hub_vnet_id" {
  description = "The ID of the Hub VNet"
  value       = azurerm_virtual_network.hub_vnet.id
}

output "vm_vnet_id" {
  description = "The ID of the VM VNet"
  value       = azurerm_virtual_network.vm_vnet.id
}

output "aiapp_vnet_id" {
  description = "The ID of the AI App VNet"
  value       = azurerm_virtual_network.aiapp_vnet.id
}

output "aiapp_agents_subnet_id" {
  description = "The ID of the agents subnet"
  value       = azurerm_subnet.aiapp_agents.id
}

output "aiapp_pe_subnet_id" {
  description = "The ID of the private endpoint subnet"
  value       = azurerm_subnet.aiapp_pe.id
}

########## Azure Firewall
##########

output "firewall_private_ip" {
  description = "The private IP of the Azure Firewall"
  value       = var.fwprovision ? azurerm_firewall.fw[0].ip_configuration[0].private_ip_address : null
}

output "firewall_public_ip" {
  description = "The public IP of the Azure Firewall"
  value       = var.fwprovision ? azurerm_public_ip.fw_pip[0].ip_address : null
}

########## AI Foundry
##########

output "ai_foundry_id" {
  description = "The ID of the AI Foundry resource"
  value       = azapi_resource.ai_foundry.id
}

output "ai_foundry_name" {
  description = "The name of the AI Foundry resource"
  value       = azapi_resource.ai_foundry.name
}

output "ai_foundry_project_id" {
  description = "The ID of the AI Foundry project"
  value       = azapi_resource.ai_foundry_project.id
}

output "ai_foundry_endpoint" {
  description = "The endpoint of the AI Foundry resource"
  value       = "https://aifoundry${random_string.random.result}.cognitiveservices.azure.com"
}

########## VM
##########

output "vm_private_ip" {
  description = "The private IP of the jump VM"
  value       = var.vmdeploy ? azurerm_network_interface.vm_nic[0].private_ip_address : null
}

########## Log Analytics
##########

output "log_analytics_workspace_id" {
  description = "The ID of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.law.id
}

########## VNet Flow Logs
##########

output "flowlogs_storage_account_id" {
  description = "The ID of the Flow Logs storage account"
  value       = azurerm_storage_account.flowlogs_storage.id
}
