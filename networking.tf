########## Hub VNet - Central Hub with Azure Firewall
##########

resource "azurerm_virtual_network" "hub_vnet" {
  name                = "${var.prefix}-vnet-hub-${random_string.random.result}"
  address_space       = [var.vnetconfig.hub_vnet_prefix]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "hub_firewall" {
  name                 = "AzureFirewallSubnet"
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = ["${local.hub_base}.0/26"]
  resource_group_name  = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "hub_bastion" {
  name                 = "AzureBastionSubnet"
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = ["${local.hub_base}.64/26"]
  resource_group_name  = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "hub_fw_mgmt" {
  name                 = "AzureFirewallManagementSubnet"
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = ["${local.hub_base}.192/26"]
  resource_group_name  = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "hub_gateway" {
  name                 = "GatewaySubnet"
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = ["${local.hub_base}.128/26"]
  resource_group_name  = azurerm_resource_group.rg.name
}

########## Spoke 1 - VM VNet for Jump Box
##########

resource "azurerm_virtual_network" "vm_vnet" {
  name                = "${var.prefix}-vnet-vm-${random_string.random.result}"
  address_space       = [var.vnetconfig.vm_vnet_prefix]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "vm_subnet" {
  name                 = "VM"
  virtual_network_name = azurerm_virtual_network.vm_vnet.name
  address_prefixes     = ["${local.vm_base}.0/26"]
  resource_group_name  = azurerm_resource_group.rg.name
}

########## Spoke 2 - AI App VNet for Foundry BYO VNet
##########

resource "azurerm_virtual_network" "aiapp_vnet" {
  name                = "${var.prefix}-vnet-aiapp-${random_string.random.result}"
  address_space       = [var.vnetconfig.aiapp_vnet_prefix]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "aiapp_pe" {
  name                 = "pe"
  virtual_network_name = azurerm_virtual_network.aiapp_vnet.name
  address_prefixes     = ["${local.aiapp_base}.0/26"]
  resource_group_name  = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "aiapp_agents" {
  name                 = "agents"
  virtual_network_name = azurerm_virtual_network.aiapp_vnet.name
  address_prefixes     = ["${local.aiapp_octets[0]}.${local.aiapp_octets[1]}.${local.aiapp_third_octet_base + 1}.0/26"]
  resource_group_name  = azurerm_resource_group.rg.name

  delegation {
    name = "Microsoft.App.environments"
    service_delegation {
      name = "Microsoft.App/environments"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action"
      ]
    }
  }
}

########## VNet Peerings - Hub and Spoke
##########

# Hub to VM VNet
resource "azurerm_virtual_network_peering" "hub_to_vm" {
  name                      = "${var.prefix}-hub-to-vm"
  resource_group_name       = azurerm_resource_group.rg.name
  virtual_network_name      = azurerm_virtual_network.hub_vnet.name
  remote_virtual_network_id = azurerm_virtual_network.vm_vnet.id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = false
}

resource "azurerm_virtual_network_peering" "vm_to_hub" {
  name                      = "${var.prefix}-vm-to-hub"
  resource_group_name       = azurerm_resource_group.rg.name
  virtual_network_name      = azurerm_virtual_network.vm_vnet.name
  remote_virtual_network_id = azurerm_virtual_network.hub_vnet.id
  allow_forwarded_traffic   = true
}

# Hub to AI App VNet
resource "azurerm_virtual_network_peering" "hub_to_aiapp" {
  name                      = "${var.prefix}-hub-to-aiapp"
  resource_group_name       = azurerm_resource_group.rg.name
  virtual_network_name      = azurerm_virtual_network.hub_vnet.name
  remote_virtual_network_id = azurerm_virtual_network.aiapp_vnet.id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = false
}

resource "azurerm_virtual_network_peering" "aiapp_to_hub" {
  name                      = "${var.prefix}-aiapp-to-hub"
  resource_group_name       = azurerm_resource_group.rg.name
  virtual_network_name      = azurerm_virtual_network.aiapp_vnet.name
  remote_virtual_network_id = azurerm_virtual_network.hub_vnet.id
  allow_forwarded_traffic   = true
}
