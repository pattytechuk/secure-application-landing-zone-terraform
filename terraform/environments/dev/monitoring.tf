data "azurerm_log_analytics_workspace" "shared" {
  provider = azurerm.shared

  name                = "law-cirrus-shared"
  resource_group_name = "rg-cirrus-monitoring"
}

resource "azurerm_application_insights" "dev" {
  name                = "appi-cirrus-dev"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name
  application_type    = "web"
  workspace_id        = data.azurerm_log_analytics_workspace.shared.id

  tags = azurerm_resource_group.app.tags
}

resource "azurerm_monitor_diagnostic_setting" "sql" {
  name                       = "diag-sql-cirrus-dev"
  target_resource_id         = "${azurerm_mssql_server.app.id}/databases/master"
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.shared.id

  enabled_log {
    category = "SQLSecurityAuditEvents"
  }

  depends_on = [
    azurerm_mssql_server_extended_auditing_policy.app
  ]
}

resource "azurerm_monitor_diagnostic_setting" "storage" {
  name                           = "diag-storage-cirrus-dev"
  target_resource_id             = "${azurerm_storage_account.app.id}/blobServices/default"
  log_analytics_workspace_id     = data.azurerm_log_analytics_workspace.shared.id
  log_analytics_destination_type = "Dedicated"

  enabled_log {
    category = "StorageRead"
  }

  enabled_log {
    category = "StorageWrite"
  }

  enabled_log {
    category = "StorageDelete"
  }
}

