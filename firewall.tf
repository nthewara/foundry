########## Log Analytics Workspace
##########

resource "azurerm_log_analytics_workspace" "law" {
  name                = "${var.prefix}-law-${random_string.random.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

########## Azure Firewall
##########

resource "azurerm_public_ip" "fw_pip" {
  count               = var.fwprovision ? 1 : 0
  name                = "${var.prefix}-pip-azfw-${random_string.random.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_firewall_policy" "fw_policy" {
  count               = var.fwprovision ? 1 : 0
  name                = "${var.prefix}-afwp-${random_string.random.result}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = var.fwsku
}

resource "azurerm_firewall_policy_rule_collection_group" "fw_rules" {
  count              = var.fwprovision ? 1 : 0
  name               = "DefaultRuleCollectionGroup"
  firewall_policy_id = azurerm_firewall_policy.fw_policy[0].id
  priority           = 200

  # Application Rules - Allow HTTP/HTTPS from any source to any destination
  application_rule_collection {
    name     = "AllowWebTraffic"
    priority = 100
    action   = "Allow"

    rule {
      name = "AllowHttpHttps"
      source_addresses = ["*"]
      destination_fqdns = ["*"]

      protocols {
        type = "Http"
        port = 80
      }
      protocols {
        type = "Https"
        port = 443
      }
    }
  }

  # Network Rules - Allow RFC1918 private traffic only
  network_rule_collection {
    name     = "AllowPrivateNetworkTraffic"
    priority = 200
    action   = "Allow"

    # 10.0.0.0/8 to 10.0.0.0/8
    rule {
      name                  = "AllowRFC1918-10to10"
      protocols             = ["Any"]
      source_addresses      = ["10.0.0.0/8"]
      destination_addresses = ["10.0.0.0/8"]
      destination_ports     = ["*"]
    }

    # 10.0.0.0/8 to 172.16.0.0/12
    rule {
      name                  = "AllowRFC1918-10to172"
      protocols             = ["Any"]
      source_addresses      = ["10.0.0.0/8"]
      destination_addresses = ["172.16.0.0/12"]
      destination_ports     = ["*"]
    }

    # 10.0.0.0/8 to 192.168.0.0/16
    rule {
      name                  = "AllowRFC1918-10to192"
      protocols             = ["Any"]
      source_addresses      = ["10.0.0.0/8"]
      destination_addresses = ["192.168.0.0/16"]
      destination_ports     = ["*"]
    }

    # 172.16.0.0/12 to 10.0.0.0/8
    rule {
      name                  = "AllowRFC1918-172to10"
      protocols             = ["Any"]
      source_addresses      = ["172.16.0.0/12"]
      destination_addresses = ["10.0.0.0/8"]
      destination_ports     = ["*"]
    }

    # 172.16.0.0/12 to 172.16.0.0/12
    rule {
      name                  = "AllowRFC1918-172to172"
      protocols             = ["Any"]
      source_addresses      = ["172.16.0.0/12"]
      destination_addresses = ["172.16.0.0/12"]
      destination_ports     = ["*"]
    }

    # 172.16.0.0/12 to 192.168.0.0/16
    rule {
      name                  = "AllowRFC1918-172to192"
      protocols             = ["Any"]
      source_addresses      = ["172.16.0.0/12"]
      destination_addresses = ["192.168.0.0/16"]
      destination_ports     = ["*"]
    }

    # 192.168.0.0/16 to 10.0.0.0/8
    rule {
      name                  = "AllowRFC1918-192to10"
      protocols             = ["Any"]
      source_addresses      = ["192.168.0.0/16"]
      destination_addresses = ["10.0.0.0/8"]
      destination_ports     = ["*"]
    }

    # 192.168.0.0/16 to 172.16.0.0/12
    rule {
      name                  = "AllowRFC1918-192to172"
      protocols             = ["Any"]
      source_addresses      = ["192.168.0.0/16"]
      destination_addresses = ["172.16.0.0/12"]
      destination_ports     = ["*"]
    }

    # 192.168.0.0/16 to 192.168.0.0/16
    rule {
      name                  = "AllowRFC1918-192to192"
      protocols             = ["Any"]
      source_addresses      = ["192.168.0.0/16"]
      destination_addresses = ["192.168.0.0/16"]
      destination_ports     = ["*"]
    }
  }
}

resource "azurerm_public_ip" "fw_mgmt_pip" {
  count               = (var.fwprovision && var.fwsku == "Basic") ? 1 : 0
  name                = "${var.prefix}-pip-azfw-mgmt-${random_string.random.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_firewall" "fw" {
  count               = var.fwprovision ? 1 : 0
  name                = "${var.prefix}-azfw-${random_string.random.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku_tier            = var.fwsku
  sku_name            = "AZFW_VNet"
  firewall_policy_id  = azurerm_firewall_policy.fw_policy[0].id

  ip_configuration {
    name                 = "${var.prefix}-azfw-ipconfig"
    subnet_id            = azurerm_subnet.hub_firewall.id
    public_ip_address_id = azurerm_public_ip.fw_pip[0].id
  }

  dynamic "management_ip_configuration" {
    for_each = var.fwsku == "Basic" ? [1] : []
    content {
      name                 = "${var.prefix}-azfw-mgmt-ipconfig"
      subnet_id            = azurerm_subnet.hub_fw_mgmt.id
      public_ip_address_id = azurerm_public_ip.fw_mgmt_pip[0].id
    }
  }
}

########## Firewall Diagnostics
##########

data "azurerm_monitor_diagnostic_categories" "fw" {
  count       = var.fwprovision ? 1 : 0
  resource_id = azurerm_firewall.fw[0].id
}

resource "azurerm_monitor_diagnostic_setting" "fw" {
  count                          = var.fwprovision ? 1 : 0
  name                           = "${var.prefix}-azfw-diag"
  target_resource_id             = azurerm_firewall.fw[0].id
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.law.id
  storage_account_id             = azurerm_storage_account.storage_account.id
  log_analytics_destination_type = "Dedicated"

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.fw[0].metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.fw[0].log_category_types
    content {
      category = enabled_log.value
    }
  }
}

########## Route Tables
##########

resource "azurerm_route_table" "rt" {
  count               = var.fwprovision ? 1 : 0
  name                = "${var.prefix}-rt-${random_string.random.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_route" "default_route" {
  count                  = var.fwprovision ? 1 : 0
  name                   = "${var.prefix}-default-route"
  resource_group_name    = azurerm_resource_group.rg.name
  route_table_name       = azurerm_route_table.rt[0].name
  address_prefix         = "0.0.0.0/0"
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = azurerm_firewall.fw[0].ip_configuration[0].private_ip_address
}

# Associate route table with VM subnet
resource "azurerm_subnet_route_table_association" "vm_rt" {
  count          = var.fwprovision ? 1 : 0
  subnet_id      = azurerm_subnet.vm_subnet.id
  route_table_id = azurerm_route_table.rt[0].id
}

# Associate route table with AI App PE subnet
resource "azurerm_subnet_route_table_association" "aiapp_pe_rt" {
  count          = var.fwprovision ? 1 : 0
  subnet_id      = azurerm_subnet.aiapp_pe.id
  route_table_id = azurerm_route_table.rt[0].id
}

# Associate route table with AI App Agents subnet
resource "azurerm_subnet_route_table_association" "aiapp_agents_rt" {
  count          = var.fwprovision ? 1 : 0
  subnet_id      = azurerm_subnet.aiapp_agents.id
  route_table_id = azurerm_route_table.rt[0].id
}

########## NSG for VM Subnet
##########

resource "azurerm_network_security_group" "vm_nsg" {
  count               = var.vmdeploy ? 1 : 0
  name                = "${var.prefix}-nsg-vm-${random_string.random.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_network_security_rule" "allow_rdp" {
  count                       = var.vmdeploy ? 1 : 0
  name                        = "AllowRDP"
  priority                    = 1000
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3389"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.vm_nsg[0].name
}

resource "azurerm_subnet_network_security_group_association" "vm_nsg" {
  count                     = var.vmdeploy ? 1 : 0
  subnet_id                 = azurerm_subnet.vm_subnet.id
  network_security_group_id = azurerm_network_security_group.vm_nsg[0].id
}

########## Azure Bastion
##########

resource "azurerm_public_ip" "bastion_pip" {
  count               = var.bastionprovision ? 1 : 0
  name                = "${var.prefix}-pip-bastion-${random_string.random.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_bastion_host" "bastion" {
  count               = var.bastionprovision ? 1 : 0
  name                = "${var.prefix}-bastion-${random_string.random.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "Developer"
  virtual_network_id  = azurerm_virtual_network.hub_vnet.id
}
