########## Diagnostic Settings for All Resources
########## Logs to Log Analytics Workspace + Storage Account
##########

########## VNet Diagnostics
##########

data "azurerm_monitor_diagnostic_categories" "hub_vnet" {
  resource_id = azurerm_virtual_network.hub_vnet.id
}

resource "azurerm_monitor_diagnostic_setting" "hub_vnet" {
  name                       = "${azurerm_virtual_network.hub_vnet.name}-diag"
  target_resource_id         = azurerm_virtual_network.hub_vnet.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
  storage_account_id         = azurerm_storage_account.storage_account.id

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.hub_vnet.metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.hub_vnet.log_category_types
    content {
      category = enabled_log.value
    }
  }
}

data "azurerm_monitor_diagnostic_categories" "vm_vnet" {
  resource_id = azurerm_virtual_network.vm_vnet.id
}

resource "azurerm_monitor_diagnostic_setting" "vm_vnet" {
  name                       = "${azurerm_virtual_network.vm_vnet.name}-diag"
  target_resource_id         = azurerm_virtual_network.vm_vnet.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
  storage_account_id         = azurerm_storage_account.storage_account.id

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.vm_vnet.metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.vm_vnet.log_category_types
    content {
      category = enabled_log.value
    }
  }
}

data "azurerm_monitor_diagnostic_categories" "aiapp_vnet" {
  resource_id = azurerm_virtual_network.aiapp_vnet.id
}

resource "azurerm_monitor_diagnostic_setting" "aiapp_vnet" {
  name                       = "${azurerm_virtual_network.aiapp_vnet.name}-diag"
  target_resource_id         = azurerm_virtual_network.aiapp_vnet.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
  storage_account_id         = azurerm_storage_account.storage_account.id

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.aiapp_vnet.metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.aiapp_vnet.log_category_types
    content {
      category = enabled_log.value
    }
  }
}

########## NSG Diagnostics
##########

data "azurerm_monitor_diagnostic_categories" "vm_nsg" {
  count       = var.vmdeploy ? 1 : 0
  resource_id = azurerm_network_security_group.vm_nsg[0].id
}

resource "azurerm_monitor_diagnostic_setting" "vm_nsg" {
  count                      = var.vmdeploy ? 1 : 0
  name                       = "${azurerm_network_security_group.vm_nsg[0].name}-diag"
  target_resource_id         = azurerm_network_security_group.vm_nsg[0].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
  storage_account_id         = azurerm_storage_account.storage_account.id

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.vm_nsg[0].metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.vm_nsg[0].log_category_types
    content {
      category = enabled_log.value
    }
  }
}

########## Public IP Diagnostics
##########

data "azurerm_monitor_diagnostic_categories" "fw_pip" {
  count       = var.fwprovision ? 1 : 0
  resource_id = azurerm_public_ip.fw_pip[0].id
}

resource "azurerm_monitor_diagnostic_setting" "fw_pip" {
  count                      = var.fwprovision ? 1 : 0
  name                       = "${azurerm_public_ip.fw_pip[0].name}-diag"
  target_resource_id         = azurerm_public_ip.fw_pip[0].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
  storage_account_id         = azurerm_storage_account.storage_account.id

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.fw_pip[0].metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.fw_pip[0].log_category_types
    content {
      category = enabled_log.value
    }
  }
}

data "azurerm_monitor_diagnostic_categories" "bastion_pip" {
  count       = var.bastionprovision ? 1 : 0
  resource_id = azurerm_public_ip.bastion_pip[0].id
}

resource "azurerm_monitor_diagnostic_setting" "bastion_pip" {
  count                      = var.bastionprovision ? 1 : 0
  name                       = "${azurerm_public_ip.bastion_pip[0].name}-diag"
  target_resource_id         = azurerm_public_ip.bastion_pip[0].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
  storage_account_id         = azurerm_storage_account.storage_account.id

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.bastion_pip[0].metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.bastion_pip[0].log_category_types
    content {
      category = enabled_log.value
    }
  }
}

########## Bastion Diagnostics
##########

data "azurerm_monitor_diagnostic_categories" "bastion" {
  count       = var.bastionprovision ? 1 : 0
  resource_id = azurerm_bastion_host.bastion[0].id
}

resource "azurerm_monitor_diagnostic_setting" "bastion" {
  count                      = var.bastionprovision ? 1 : 0
  name                       = "${azurerm_bastion_host.bastion[0].name}-diag"
  target_resource_id         = azurerm_bastion_host.bastion[0].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
  storage_account_id         = azurerm_storage_account.storage_account.id

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.bastion[0].metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.bastion[0].log_category_types
    content {
      category = enabled_log.value
    }
  }
}

########## Storage Account Diagnostics (Blob)
##########

data "azurerm_monitor_diagnostic_categories" "storage_blob" {
  resource_id = "${azurerm_storage_account.storage_account.id}/blobServices/default"
}

resource "azurerm_monitor_diagnostic_setting" "storage_blob" {
  name                       = "${azurerm_storage_account.storage_account.name}-blob-diag"
  target_resource_id         = "${azurerm_storage_account.storage_account.id}/blobServices/default"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.storage_blob.metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.storage_blob.log_category_types
    content {
      category = enabled_log.value
    }
  }
}

########## CosmosDB Diagnostics
##########

data "azurerm_monitor_diagnostic_categories" "cosmosdb" {
  resource_id = azurerm_cosmosdb_account.cosmosdb.id
}

resource "azurerm_monitor_diagnostic_setting" "cosmosdb" {
  name                       = "${azurerm_cosmosdb_account.cosmosdb.name}-diag"
  target_resource_id         = azurerm_cosmosdb_account.cosmosdb.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
  storage_account_id         = azurerm_storage_account.storage_account.id

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.cosmosdb.metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.cosmosdb.log_category_types
    content {
      category = enabled_log.value
    }
  }
}

########## AI Search Diagnostics
##########

data "azurerm_monitor_diagnostic_categories" "ai_search" {
  resource_id = azapi_resource.ai_search.id
}

resource "azurerm_monitor_diagnostic_setting" "ai_search" {
  name                       = "${azapi_resource.ai_search.name}-diag"
  target_resource_id         = azapi_resource.ai_search.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
  storage_account_id         = azurerm_storage_account.storage_account.id

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.ai_search.metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.ai_search.log_category_types
    content {
      category = enabled_log.value
    }
  }
}

########## AI Foundry Account (Cognitive Services) Diagnostics
##########

data "azurerm_monitor_diagnostic_categories" "ai_foundry" {
  resource_id = azapi_resource.ai_foundry.id
}

resource "azurerm_monitor_diagnostic_setting" "ai_foundry" {
  name                       = "${azapi_resource.ai_foundry.name}-diag"
  target_resource_id         = azapi_resource.ai_foundry.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
  storage_account_id         = azurerm_storage_account.storage_account.id

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.ai_foundry.metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.ai_foundry.log_category_types
    content {
      category = enabled_log.value
    }
  }
}

########## AI Foundry Project Diagnostics
##########
# Diagnostic settings for the AI Foundry Project (child of the Cognitive Services account).
# Sends Audit, RequestResponse, Trace, and AzureOpenAI logs/metrics to LAW + Storage.

data "azurerm_monitor_diagnostic_categories" "ai_foundry_project" {
  depends_on  = [azapi_resource.ai_foundry_project]
  resource_id = azapi_resource.ai_foundry_project.id
}

resource "azurerm_monitor_diagnostic_setting" "ai_foundry_project" {
  name                       = "${azapi_resource.ai_foundry_project.name}-diag"
  target_resource_id         = azapi_resource.ai_foundry_project.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
  storage_account_id         = azurerm_storage_account.storage_account.id

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.ai_foundry_project.metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.ai_foundry_project.log_category_types
    content {
      category = enabled_log.value
    }
  }
}

########## Log Analytics Workspace Diagnostics
##########

data "azurerm_monitor_diagnostic_categories" "law" {
  resource_id = azurerm_log_analytics_workspace.law.id
}

resource "azurerm_monitor_diagnostic_setting" "law" {
  name               = "${azurerm_log_analytics_workspace.law.name}-diag"
  target_resource_id = azurerm_log_analytics_workspace.law.id
  storage_account_id = azurerm_storage_account.storage_account.id

  dynamic "metric" {
    for_each = data.azurerm_monitor_diagnostic_categories.law.metrics
    content {
      category = metric.value
    }
  }

  dynamic "enabled_log" {
    for_each = data.azurerm_monitor_diagnostic_categories.law.log_category_types
    content {
      category = enabled_log.value
    }
  }
}

########## Key Vault Diagnostics (if referenced)
##########

# Note: Key Vault diagnostics would require the Key Vault to be in the same subscription
# and accessible. If needed, add diagnostics for the Key Vault separately.

########## VNet Flow Logs
##########

# Network Watcher is auto-created by Azure per region
# We reference the existing Network Watcher

data "azurerm_network_watcher" "network_watcher" {
  name                = "NetworkWatcher_${var.location}"
  resource_group_name = "NetworkWatcherRG"
}

# Storage account for VNet Flow Logs
resource "azurerm_storage_account" "flowlogs_storage" {
  name                = "flowlogs${random_string.random.result}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location

  account_kind             = "StorageV2"
  account_tier             = "Standard"
  account_replication_type = "LRS"

  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
}

# Hub VNet Flow Log
resource "azapi_resource" "hub_vnet_flow_log" {
  type      = "Microsoft.Network/networkWatchers/flowLogs@2024-05-01"
  name      = "${azurerm_virtual_network.hub_vnet.name}-flowlog"
  location  = var.location
  parent_id = data.azurerm_network_watcher.network_watcher.id

  body = {
    properties = {
      targetResourceId = azurerm_virtual_network.hub_vnet.id
      storageId        = azurerm_storage_account.flowlogs_storage.id
      enabled          = true
      flowAnalyticsConfiguration = {
        networkWatcherFlowAnalyticsConfiguration = {
          enabled                  = true
          workspaceResourceId      = azurerm_log_analytics_workspace.law.id
          workspaceRegion          = var.location
          workspaceId              = azurerm_log_analytics_workspace.law.workspace_id
          trafficAnalyticsInterval = 10
        }
      }
      retentionPolicy = {
        days    = 30
        enabled = true
      }
    }
  }
}

# VM VNet Flow Log
resource "azapi_resource" "vm_vnet_flow_log" {
  type      = "Microsoft.Network/networkWatchers/flowLogs@2024-05-01"
  name      = "${azurerm_virtual_network.vm_vnet.name}-flowlog"
  location  = var.location
  parent_id = data.azurerm_network_watcher.network_watcher.id

  body = {
    properties = {
      targetResourceId = azurerm_virtual_network.vm_vnet.id
      storageId        = azurerm_storage_account.flowlogs_storage.id
      enabled          = true
      flowAnalyticsConfiguration = {
        networkWatcherFlowAnalyticsConfiguration = {
          enabled                  = true
          workspaceResourceId      = azurerm_log_analytics_workspace.law.id
          workspaceRegion          = var.location
          workspaceId              = azurerm_log_analytics_workspace.law.workspace_id
          trafficAnalyticsInterval = 10
        }
      }
      retentionPolicy = {
        days    = 30
        enabled = true
      }
    }
  }
}

# AI App VNet Flow Log
resource "azapi_resource" "aiapp_vnet_flow_log" {
  type      = "Microsoft.Network/networkWatchers/flowLogs@2024-05-01"
  name      = "${azurerm_virtual_network.aiapp_vnet.name}-flowlog"
  location  = var.location
  parent_id = data.azurerm_network_watcher.network_watcher.id

  body = {
    properties = {
      targetResourceId = azurerm_virtual_network.aiapp_vnet.id
      storageId        = azurerm_storage_account.flowlogs_storage.id
      enabled          = true
      flowAnalyticsConfiguration = {
        networkWatcherFlowAnalyticsConfiguration = {
          enabled                  = true
          workspaceResourceId      = azurerm_log_analytics_workspace.law.id
          workspaceRegion          = var.location
          workspaceId              = azurerm_log_analytics_workspace.law.workspace_id
          trafficAnalyticsInterval = 10
        }
      }
      retentionPolicy = {
        days    = 30
        enabled = true
      }
    }
  }
}
