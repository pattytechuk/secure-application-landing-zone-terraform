# Secure Enterprise Cloud & AI Landing Zone

An Azure security engineering project that builds a reproducible, privately connected PaaS application platform and extends it into a secure generative AI architecture using Terraform.

## Project overview
This project demonstrates the design, implementation, hardening, governance and security validation of an Azure application and gen AI platform. It extends the existing Contoso University .NET application with a separate Python AI service that answers university-policy questions through retrieval-augmented generation (RAG), alongside a constrained AI agent.

The architecture applies zero-trust principles, defence in depth, least privilege and secure-by-design practices across infrastructure, data, identities, applications and AI services.

## Architecture
<img width="2460" height="1410" alt="Lab 2 Architecture 12 2026" src="https://github.com/user-attachments/assets/b3de12fc-b2eb-4060-96ab-ec34409959e2" />

The landing zone uses separate Dev and Prod environment boundaries, environment-specific Terraform state, isolated networking and workload identities, and shared management services for state and security telemetry. Dev is the primary AI security validation environment; production promotion is controlled and scoped to approved workloads.


## Core security capabilities

| Security domain | Implementation |
| --- | --- |
| Identity and access | Microsoft Entra ID, workload managed identities, scoped Azure RBAC, Entra-only SQL authentication and separation of caller, deployment, ingestion and agent permissions |
| Private networking | Isolated environment VNets, App Service VNet integration, Private Endpoints, Private DNS, deny-by-default network configurations and controlled private deployment access |
| Data protection | Keyless workload authentication, secure transport, encryption at rest, Key Vault soft delete and purge protection, SQL backup retention, Blob and container soft delete |
| AI and RAG security | Approved synthetic document corpus, isolated retrieval indexes, scoped ingestion and retrieval identities, private model access and application-enforced authorization |
| Agent security | Restricted tool capabilities, scoped agent and downstream identities, input validation, deterministic authorization and independently enforced human approval |
| API security | Authenticated APIM gateway routes, request and token controls, model access restrictions, and Application Gateway WAF security exercise |
| Governance | Version-controlled Azure Policy definitions, initiatives, assignments, exceptions, compliance assessment and scoped remediation |
| Monitoring | Centralized diagnostics and audit logging, Application Insights, Log Analytics and investigation of cloud and AI security events |
| Operational resilience | Environment-specific deployments, recovery procedures, controlled teardown, cost management and reproducible rebuild validation |

## Infrastructure as Code and DevSecOps
Terraform is the authoritative source for Azure infrastructure and governance configuration. Reusable modules and independent environment configurations provide a consistent deployment model while preserving separate state and security boundaries.

The secure delivery workflow incorporates:

- GitHub Actions CI/CD, feature branches, pull requests and protected deployment approval gates.
- Federated Azure authentication using OpenID Connect (OIDC), rather than long-lived deployment secrets.
- Terraform formatting, validation, plan review and approved deployment.
- Infrastructure security scanning with Checkov and automated application security tests.
- Dependency and secrets review, protected workflow configuration and controlled artifact promotion.
- Private-network deployment and validation paths, with environment-scoped identities and permissions.
Azure Policy is managed as code using built-in definitions where possible and custom rules where required. Controls are evaluated in Audit before selective enforcement with Deny; corrective effects use scoped remediation identities.


## Technology stack

| Area | Technologies |
| --- | --- |
| Azure platform | App Service, Azure SQL, Blob Storage, Key Vault, Virtual Networks, Private Link, Private DNS |
| AI services | Microsoft Foundry, Azure OpenAI, Azure AI Search, Foundry Agent Service |
| AI application and gateway | Python, retrieval-augmented generation (RAG), Azure API Management, AI guardrails |
| Identity | Microsoft Entra ID, managed identities, Azure RBAC, workload federation and agent identity |
| IaC and governance | Terraform, Azure Policy, Policy-as-Code |
| DevSecOps | Git, GitHub Actions, OIDC, Checkov, OWASP ZAP, GitHub Copilot, Claude Code |
| Monitoring | Azure Monitor, Application Insights, Log Analytics, KQL |
| Application and automation | .NET, PowerShell 7, Azure PowerShell, Python |


## Standards and frameworks

The project draws on recognized cloud and AI security guidance:

- Microsoft Cloud Security Benchmark (MCSB) — Azure security control mapping and assessment.
- NIST AI Risk Management Framework (AI RMF) and Generative AI Profile — AI risk governance and management.
- NIST Secure Software Development Framework — secure software delivery.
- NCSC Guidelines for Secure AI System Development — secure AI design, development, deployment and operations.
- UK Cyber Security Code of Practice for AI — AI security lifecycle and assurance guidance.
- OWASP GenAI Security Project — generative AI and agentic application security risks.
- MITRE ATLAS — adversarial AI threat techniques and testing.

