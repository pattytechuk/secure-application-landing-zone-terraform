# Private DNS Design

## Objective and security rationale

The Dev environment uses Azure Private DNS to translate the original public
service names of private resources into addresses in
`vnet-cirrus-dev` (`10.20.0.0/16`). The Private DNS configuration was
implemented during Phase 5 and reviewed during Phase 6. It keeps application
configuration stable while allowing Azure services to be reached through
private endpoints.

The private DNS zones are environment-local: they belong to
`rg-cirrus-app-dev` and are linked only to `vnet-cirrus-dev`. This avoids
sharing private name resolution with another environment and preserves the
separation between Dev and Prod.

## Why private endpoints alone are insufficient

A private endpoint supplies a private IP in `snet-private-endpoints`
(`10.20.2.0/24`) and changes which network path can reach a service, but it
does not by itself cause clients to use that IP. Clients can still resolve the
service's public FQDN publicly and attempt public connectivity.

Private DNS provides the name-to-private-address mapping for clients inside a
linked VNet. DNS zone groups then keep the A records associated with private
endpoints synchronized automatically. Public network access and firewall
settings provide separate data-plane controls.

## DNS resolution flow

```text
Application or diagnostic client
          |
          v
Original Azure FQDN
          |
          +-- public DNS CNAME --> <resource>.privatelink.<zone>
                                          |
                                          v
                              Linked Azure Private DNS zone
                                          |
                                          v
                              Private endpoint A record
                                          |
                                          v
                         Private IP in 10.20.2.0/24
```

Azure's public DNS returns a CNAME to the service's `privatelink` name.
For a client using the linked private DNS zone, Azure resolves that name to the
private endpoint IP. Without a private DNS zone or equivalent DNS forwarding,
the original FQDN normally resolves publicly and private resolution cannot be
guaranteed.

The expected Dev private endpoint IPs are application-private DNS mappings,
not addresses assigned to the target services themselves:

- SQL private endpoint: `10.20.2.4`
- Key Vault private endpoint: `10.20.2.5`
- Web App private endpoint: `10.20.2.6`
- Storage private endpoint: `10.20.2.7`
- API private endpoint: `10.20.2.8`

## Private endpoint and zone mapping

| Target resource | Private endpoint Terraform resource | Subresource | Private DNS zone | Zone Terraform resource |
|---|---|---|---|---|
| `azurerm_mssql_server.app` | `azurerm_private_endpoint.sql` | `sqlServer` | `privatelink.database.windows.net` | `azurerm_private_dns_zone.sql` |
| `azurerm_key_vault.app` | `azurerm_private_endpoint.key_vault` | `vault` | `privatelink.vaultcore.azure.net` | `azurerm_private_dns_zone.key_vault` |
| `azurerm_storage_account.app` | `azurerm_private_endpoint.storage` | `blob` | `privatelink.blob.core.windows.net` | `azurerm_private_dns_zone.storage` |
| `azurerm_linux_web_app.web` | `azurerm_private_endpoint.web` | `sites` | `privatelink.azurewebsites.net` | `azurerm_private_dns_zone.app_service` |
| `azurerm_linux_web_app.api` | `azurerm_private_endpoint.api` | `sites` | `privatelink.azurewebsites.net` | `azurerm_private_dns_zone.app_service` |

All endpoints use `module.networking.private_endpoint_subnet_id` and automatic
private service connections.

## Environment-local DNS architecture

The networking module creates the Dev VNet and two application subnets:

```text
vnet-cirrus-dev (10.20.0.0/16)
+-- snet-app-integration (10.20.1.0/24)
|   +-- delegated to Microsoft.Web/serverFarms
|   +-- Web App and API VNet integration
|
+-- snet-private-endpoints (10.20.2.0/24)
    +-- SQL, Key Vault, Storage, Web and API private endpoints
```

The four zones are resources in the Dev resource group, not copies in Prod:

- `privatelink.database.windows.net`
- `privatelink.vaultcore.azure.net`
- `privatelink.blob.core.windows.net`
- `privatelink.azurewebsites.net`

Each zone has a `azurerm_private_dns_zone_virtual_network_link` to
`module.networking.vnet_id`. The SQL, Key Vault, Storage and App Service links
are therefore only resolvable from `vnet-cirrus-dev`, subject to normal Azure
DNS forwarding and network reachability.

## Terraform resources and implicit dependencies

The private endpoint resources depend on the target resources and on the
private endpoint subnet:

```hcl
resource "azurerm_private_endpoint" "key_vault" {
  name                = "pe-cirrus-key-vault-dev"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name
  subnet_id           = module.networking.private_endpoint_subnet_id

  private_service_connection {
    name                           = "psc-cirrus-key-vault-dev"
    private_connection_resource_id = azurerm_key_vault.app.id
    subresource_names              = ["vault"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.key_vault.id]
  }
}
```

Terraform creates implicit dependencies when resource IDs are used. In this
architecture, private endpoints depend on the subnet and target resource IDs;
DNS zone groups depend on both the private endpoint and zone resources; and
VNet links depend on the zone and `module.networking.vnet_id`.

The module exports `vnet_id`, `integration_subnet_id` and
`private_endpoint_subnet_id`; the Dev environment consumes these outputs in
`main.tf` and private networking resources.

## Private DNS zone groups

Every private endpoint has a `private_dns_zone_group` named `default`.
Associating a zone group with the zone tells Azure to manage the records
for the private endpoint in that zone:

```hcl
private_dns_zone_group {
  name                 = "default"
  private_dns_zone_ids = [azurerm_private_dns_zone.app_service.id]
}
```

Azure creates, updates or removes the relevant A record lifecycle with the
private endpoint connection. Manual DNS A record management is not required.
The Web and API endpoints share `privatelink.azurewebsites.net`.

## Automatic VNet registration

The private zone links set `registration_enabled = false` (the SQL link follows
the same default behavior). Automatic registration is intended for VM names
that should be registered in a zone. It is not appropriate here because DNS
records are generated from private endpoint targets and must remain tied to
those Azure-managed private IP mappings.

## App Service and SCM records

App Service private endpoints use the `sites` subresource. The App Service
zone is shared for the Web and API apps:

- Web App: `app-cirrus-web-dev.azurewebsites.net`
- Web SCM: `app-cirrus-web-dev.scm.azurewebsites.net`
- API: `app-cirrus-api-dev.azurewebsites.net`
- API SCM: `app-cirrus-api-dev.scm.azurewebsites.net`

SCM/DNS names are administrative and deployment endpoints. They resolve through
the same App Service private DNS zone and may require separate App Service
site/SCM access restrictions.

## Original service FQDNs

Connection strings and application settings retain the original service
FQDNs, for example:

```hcl
ConnectionStrings__ContosoUniversityAPIContext =
  "Server=tcp:${azurerm_mssql_server.app.fully_qualified_domain_name},1433;Database=${azurerm_mssql_database.app.name};Authentication=Active Directory Managed Identity;Encrypt=True;TrustServerCertificate=False;"
```

The Web App setting uses
`https://${azurerm_linux_web_app.api.default_hostname}/` for the API. This
preserves Azure-native names and TLS certificate expectations while DNS
resolution determines whether the private or public address is used.
Hardcoding private endpoint IP addresses would make application configuration
less resilient to IP changes and would bypass Azure DNS lifecycle management.

## P2S VPN and deployment runner DNS resolution

The Dev P2S configuration has not been retained as an active Terraform
gateway in the current Phase 5 configuration. A future P2S client would need
Azure Private DNS resolution and routes to the Dev VNet to reach private
endpoints. DNS alone does not grant network access or authenticate the client.

Deployment runners must use DNS and network paths that can reach private
endpoints. A runner outside the VNet can resolve private names only if it is
connected to the VNet or uses a resolver that forwards to Azure Private DNS.
A public GitHub or separate cloud runner must not be assumed to see Private
DNS zone records directly.

Azure VPN and deployment runner DNS behavior should be tested deliberately
before relying on private-only deployment or administration.

## Security benefits and architectural limitations

Benefits:

- Private IP addressing for data-plane access inside `vnet-cirrus-dev`.
- Environment-local DNS records instead of shared zones for Dev and Prod.
- Automatic DNS A record lifecycle management by private DNS zone groups.
- Original service FQDNs and application configuration remain stable.
- Network isolation supports public-network-access restrictions at the target
  services.

Limitations:

- Private endpoints and DNS zones do not enforce public access restrictions by
  themselves.
- A private DNS link does not make a private zone accessible to resources
  outside the linked VNet.
- Web-to-API communication and App Service-to-data traffic require VNet
  integration or another valid private routing path.
- P2S connectivity, custom resolvers and deployment runners require separate
  DNS and network design.
- Private DNS does not provide authentication or authorization.

Live DNS resolution testing and deliberate DNS failure simulation were
intentionally skipped during the Phase 5 implementation and Phase 6 review.
Runtime connectivity should not be inferred from the Terraform configuration
alone.
