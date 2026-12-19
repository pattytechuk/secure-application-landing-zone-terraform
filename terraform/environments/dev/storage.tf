resource "azurerm_storage_account" "app" {
  name                     = "stcirruslzdev01"
  resource_group_name      = azurerm_resource_group.app.name
  location                 = azurerm_resource_group.app.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false
  default_to_oauth_authentication = true
  public_network_access_enabled   = false

  blob_properties {
    delete_retention_policy {
      days                     = 7
      permanent_delete_enabled = false
    }

    container_delete_retention_policy {
      days = 7
    }
  }

  network_rules {
    default_action = "Deny"
    bypass         = ["None"]
  }

  tags = azurerm_resource_group.app.tags
}