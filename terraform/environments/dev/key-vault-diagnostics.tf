resource "azurerm_monitor_diagnostic_setting" "key_vault" {
  name                           = "diag-kv-cirrus-dev"
  target_resource_id             = azurerm_key_vault.app.id
  log_analytics_workspace_id     = data.azurerm_log_analytics_workspace.shared.id
  log_analytics_destination_type = "Dedicated"

  enabled_log {
    category = "AuditEvent"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
