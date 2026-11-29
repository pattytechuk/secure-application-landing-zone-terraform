# Creates the private DNS zone used to look up Azure SQL private endpoints. #

resource "azurerm_private_dns_zone" "sql" {

  # Azure's designated private DNS zone name for Azure SQL.
  name = "privatelink.database.windows.net"

  # Places the DNS zone in the Dev application resource group.
  resource_group_name = azurerm_resource_group.app.name

  # Uses the same tags as the resource group designated in main.tf
  tags = azurerm_resource_group.app.tags
}

# Links the private DNS zone to the Dev virtual network.
resource "azurerm_private_dns_zone_virtual_network_link" "sql" {

  # Name of the link in Azure.
  name = "link-cirrus-sql-dev"

  # Places the link in the DNS zone's resource group.
  resource_group_name = azurerm_resource_group.app.name

  # Identifies the DNS zone to link.
  private_dns_zone_name = azurerm_private_dns_zone.sql.name

  # Identifies the VNet that can use this DNS zone.
  virtual_network_id = module.networking.vnet_id

  # Uses the same tags as the resource group.
  tags = azurerm_resource_group.app.tags
}

resource "azurerm_private_dns_zone" "key_vault" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = azurerm_resource_group.app.name
  tags                = azurerm_resource_group.app.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "key_vault" {
  name                  = "link-cirrus-key-vault-dev"
  resource_group_name   = azurerm_resource_group.app.name
  private_dns_zone_name = azurerm_private_dns_zone.key_vault.name
  virtual_network_id    = module.networking.vnet_id
  registration_enabled  = false
  tags                  = azurerm_resource_group.app.tags
}

resource "azurerm_private_dns_zone" "storage" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.app.name
  tags                = azurerm_resource_group.app.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "storage" {
  name                  = "link-cirrus-storage-dev"
  resource_group_name   = azurerm_resource_group.app.name
  private_dns_zone_name = azurerm_private_dns_zone.storage.name
  virtual_network_id    = module.networking.vnet_id
  registration_enabled  = false
  tags                  = azurerm_resource_group.app.tags
}

resource "azurerm_private_dns_zone" "app_service" {
  name                = "privatelink.azurewebsites.net"
  resource_group_name = azurerm_resource_group.app.name
  tags                = azurerm_resource_group.app.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "app_service" {
  name                  = "link-cirrus-app-service-dev"
  resource_group_name   = azurerm_resource_group.app.name
  private_dns_zone_name = azurerm_private_dns_zone.app_service.name
  virtual_network_id    = module.networking.vnet_id
  registration_enabled  = false
  tags                  = azurerm_resource_group.app.tags
}