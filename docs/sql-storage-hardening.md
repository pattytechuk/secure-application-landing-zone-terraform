Phase 8 — Azure SQL and Storage Hardening

Project: Cirrus Security — Secure Enterprise Cloud & AI Landing Zone
Environment: Dev
Date: 19 December 2026

Objective

Secure Azure SQL and Blob Storage using private networking, Entra ID authentication, least privilege, encryption, data recovery and audit logging. Prepare the existing data foundation for future AI workloads. The separate Terraform state storage account is outside this review.

Azure SQL findings

Private networking: The existing SQL private endpoint and Private DNS zone were configured through Terraform in private-endpoints.tf and private-dns.tf. DNS testing from the API App Service confirmed that sql-cirrus-dev.database.windows.net resolves to 10.20.2.4.

Public access: Public network access is disabled in sql.tf. A direct SSMS connection from the external workstation failed with error 47073, confirming that the connection was blocked by the public network restriction.

Authentication and authorization: Entra-only authentication was confirmed during the configuration review. The API's system-assigned managed identity and managed-identity SQL connection string are defined in app-service.tf. The API successfully returned six course records. The exact database-level permissions were not independently revalidated.

Encryption: The minimum SQL TLS version is 1.2. The API connection string requires encryption and server certificate validation. Transparent Data Encryption was already enabled using platform-managed keys.

Backup protection: Seven-day short-term backup retention was made explicit in sql.tf. This matches the previously observed Azure backup policy. No backup recovery test was performed.

Auditing: Server-level SQL auditing was added in sql.tf. A diagnostic setting in monitoring.tf enables SQLSecurityAuditEvents on the server's master database and sends them to the shared Log Analytics workspace. The Terraform changes were applied, but log ingestion was not independently verified.

Azure Storage findings

Private networking: The existing storage private endpoint targets the Blob service specifically. The API App Service resolved stcirruslzdev01.blob.core.windows.net to 10.20.2.7. An HTTPS request returned HTTP 400, demonstrating network reachability but not blob authorization.

Public access and authentication: The reviewed storage.tf configuration disables public network access, anonymous blob access and Shared Key authentication. Entra ID authorization is preferred. HTTPS is required and the minimum TLS version is 1.2.

Data recovery: Blob and container soft delete were enabled through Terraform with seven-day retention periods. Both settings were verified in the Azure Portal. Recovery was not tested.

Storage firewall: Network rules were added to storage.tf with default_action set to Deny and bypass set to None. Azure PowerShell confirmed both settings after deployment. This provides defence in depth and removes the trusted Azure services network exception.

Storage RBAC: The role assignment review identified no blob-data or workload identity grants at the account or inherited scopes. No new storage access was granted because the existing application does not have a demonstrated requirement for it. Container-level permissions were not independently reviewed.

Diagnostic logging: The Blob diagnostic configuration in monitoring.tf enables StorageRead, StorageWrite and StorageDelete and targets the existing shared Log Analytics workspace. Deployment and log ingestion still require confirmation. We have not enabled diagnostic settings or private endpoints for unused File, Queue, Table or DFS services.

Security testing results

Authorized API SQL read: Passed. The API returned six course records.

Private SQL DNS resolution: Passed. The service hostname resolved to 10.20.2.4.

Private Blob DNS resolution: Passed. The service hostname resolved to 10.20.2.7.

Private Blob HTTPS reachability: Passed. The service returned HTTP 400, confirming reachability rather than authorization.

Direct public SQL connection: Passed. SSMS returned error 47073 because public network access was disabled.

Storage firewall verification: Passed. Get-AzStorageAccountNetworkRuleSet returned DefaultAction Deny and Bypass None.

Unauthorized SQL query: Not tested. A separate unauthorized database principal was not tested from an approved private path.

Private Blob authorization and public Blob denial: Not tested. Defer to Phase 12 when the synthetic RAG corpus and authorized workload identities are introduced.

SQL and Blob log ingestion: Not verified. Confirm diagnostic configuration and validate ingestion during the monitoring phase.

Residual risks and follow-up

A historical SQL public IP firewall rule remains configured but is dormant while public network access is disabled. Review removal through an approved procedure without reopening public access solely for cleanup.

Owner assignments exist at management group and subscription scope, along with User Access Administrator at root scope. Review these privileged assignments during governance and security assessment. Do not remove required administrative access without a recovery plan.

Database permissions need a repeatable SQL bootstrap process and a separate negative authorization test.

When the AI workload is introduced, assign narrowly scoped Blob data roles and test permitted and unauthorized access using synthetic data. Distinguish network rejection from RBAC denial.

Verify audit log delivery and establish security monitoring in Phase 16. Test recovery and rebuild procedures where appropriate in Phase 18.

Defender paid plans, customer-managed encryption keys and additional storage services remain outside the implementation scope of this phase.

Terraform changes

terraform/environments/dev/sql.tf — explicit backup retention and SQL server auditing.

terraform/environments/dev/storage.tf — Blob and container soft delete, default-deny firewall and removal of the trusted-service bypass.

terraform/environments/dev/monitoring.tf — SQL audit delivery and Blob diagnostic configuration. Blob deployment remains to be confirmed.

Existing private endpoint, DNS and managed identity configuration was retained. Review the actual Git diff before committing.

Conclusion

Phase 8 established a hardened data foundation for the existing application and future AI workloads. Private connectivity and public SQL denial were demonstrated, and the storage firewall and recovery settings were verified. Remaining authorization, log-ingestion and recovery tests are explicitly tracked rather than treated as completed