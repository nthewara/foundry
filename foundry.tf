########## Storage Account for Agent Data
##########

resource "azurerm_storage_account" "storage_account" {
  name                = "aifoundry${random_string.random.result}storage"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location

  account_kind             = "StorageV2"
  account_tier             = "Standard"
  account_replication_type = "ZRS"

  shared_access_key_enabled       = false
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }
}

########## Cosmos DB for Agent Threads
##########

resource "azurerm_cosmosdb_account" "cosmosdb" {
  name                = "aifoundry${random_string.random.result}cosmosdb"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  offer_type                        = "Standard"
  kind                              = "GlobalDocumentDB"
  free_tier_enabled                 = false
  local_authentication_disabled     = true
  public_network_access_enabled     = false
  automatic_failover_enabled        = false
  multiple_write_locations_enabled  = false

  consistency_policy {
    consistency_level = "Session"
  }

  geo_location {
    location          = azurerm_resource_group.rg.location
    failover_priority = 0
    zone_redundant    = false
  }
}

########## AI Search
##########

resource "azapi_resource" "ai_search" {
  type                      = "Microsoft.Search/searchServices@2025-05-01"
  name                      = "aifoundry${random_string.random.result}search"
  parent_id                 = azurerm_resource_group.rg.id
  location                  = azurerm_resource_group.rg.location
  schema_validation_enabled = true

  body = {
    sku = {
      name = "standard"
    }
    identity = {
      type = "SystemAssigned"
    }
    properties = {
      replicaCount        = 1
      partitionCount      = 1
      hostingMode         = "Default"
      semanticSearch      = "disabled"
      disableLocalAuth    = false
      publicNetworkAccess = "Disabled"
      authOptions = {
        aadOrApiKey = {
          aadAuthFailureMode = "http401WithBearerChallenge"
        }
      }
      networkRuleSet = {
        bypass = "None"
      }
    }
  }
}

########## AI Foundry Resource
##########

resource "azapi_resource" "ai_foundry" {
  type                      = "Microsoft.CognitiveServices/accounts@2025-06-01"
  name                      = "aifoundry${random_string.random.result}"
  parent_id                 = azurerm_resource_group.rg.id
  location                  = azurerm_resource_group.rg.location
  schema_validation_enabled = false

  body = {
    kind = "AIServices"
    sku = {
      name = "S0"
    }
    identity = {
      type = "SystemAssigned"
    }
    properties = {
      disableLocalAuth       = false
      allowProjectManagement = true
      customSubDomainName    = "aifoundry${random_string.random.result}"
      publicNetworkAccess    = "Disabled"
      networkAcls = {
        defaultAction = "Allow"
      }
      networkInjections = [
        {
          scenario                   = "agent"
          subnetArmId                = azurerm_subnet.aiapp_agents.id
          useMicrosoftManagedNetwork = false
        }
      ]
    }
  }
}

########## GPT-4o Global Standard Deployment
##########

resource "azurerm_cognitive_deployment" "gpt_4o" {
  depends_on = [azapi_resource.ai_foundry]

  name                 = "gpt-4o"
  cognitive_account_id = azapi_resource.ai_foundry.id

  sku {
    name     = "GlobalStandard"
    capacity = 10
  }

  model {
    format  = "OpenAI"
    name    = "gpt-4o"
    version = "2024-11-20"
  }
}
