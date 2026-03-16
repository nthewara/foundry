########## Private DNS Zones
##########

resource "azurerm_private_dns_zone" "zones" {
  for_each            = toset(var.private_dns_zones)
  name                = each.value
  resource_group_name = azurerm_resource_group.rg.name
}

########## Private DNS Zone Links - Hub VNet
##########

resource "azurerm_private_dns_zone_virtual_network_link" "hub_links" {
  for_each              = azurerm_private_dns_zone.zones
  name                  = "${var.prefix}-hub-link"
  resource_group_name   = azurerm_resource_group.rg.name
  private_dns_zone_name = each.value.name
  virtual_network_id    = azurerm_virtual_network.hub_vnet.id
  registration_enabled  = false
}

########## Private DNS Zone Links - VM VNet
##########

resource "azurerm_private_dns_zone_virtual_network_link" "vm_links" {
  for_each              = azurerm_private_dns_zone.zones
  name                  = "${var.prefix}-vm-link"
  resource_group_name   = azurerm_resource_group.rg.name
  private_dns_zone_name = each.value.name
  virtual_network_id    = azurerm_virtual_network.vm_vnet.id
  registration_enabled  = false
}

########## Private DNS Zone Links - AI App VNet
##########

resource "azurerm_private_dns_zone_virtual_network_link" "aiapp_links" {
  for_each              = azurerm_private_dns_zone.zones
  name                  = "${var.prefix}-aiapp-link"
  resource_group_name   = azurerm_resource_group.rg.name
  private_dns_zone_name = each.value.name
  virtual_network_id    = azurerm_virtual_network.aiapp_vnet.id
  registration_enabled  = false
}
