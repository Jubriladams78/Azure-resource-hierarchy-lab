# Azure Resource Hierarchy Lab

![Azure](https://img.shields.io/badge/Azure-Governance-0078D4?logo=microsoftazure)
![AZ-104](https://img.shields.io/badge/Aligned-AZ--104-5C2D91)
![Status](https://img.shields.io/badge/Status-Documented_Lab-success)

A hands-on Azure governance lab demonstrating how management groups, subscriptions, resource groups, RBAC, Azure Policy, tagging, and cost controls work together. The repository includes screenshots from the implemented environment and documents the design decisions behind it.

## What This Lab Demonstrates

- Management-group hierarchy for inherited governance
- Subscription placement beneath a workload management group
- Resource-group organization by responsibility
- Consistent tagging for environment, ownership, cost center, and service tier
- Least-privilege RBAC assignments
- Azure Policy for tag auditing and allowed-location enforcement
- Policy compliance review and budget-alert configuration
- Service-principal and application-registration concepts

## Architecture

```mermaid
flowchart TD
    A["Tenant Root Group"] --> B["mg-jjadams-root"]
    B --> C["mg-jjadams-workloads"]
    C --> D["Azure Subscription"]
    D --> E["rg-hierarchy-core"]
    D --> F["rg-hierarchy-network"]
    D --> G["rg-hierarchy-compute"]
```

| Resource group | Region | Purpose |
|---|---|---|
| `rg-hierarchy-core` | East US | Governance, Key Vault, and Log Analytics |
| `rg-hierarchy-network` | East US | Virtual network, subnets, and network security |
| `rg-hierarchy-compute` | East US | Compute and storage workloads |

## Governance Decisions

### Scope and inheritance

Controls are applied as high in the hierarchy as practical so subscriptions and resource groups inherit consistent guardrails. Workload-specific exceptions should be documented and applied at the narrowest appropriate scope.

### Identity and access

RBAC follows least privilege. Assignments should be granted to groups or managed identities where possible instead of individual accounts or long-lived credentials.

### Policy

- **Required tags:** audit resources missing required ownership or cost metadata.
- **Allowed locations:** restrict deployments to approved Azure regions.
- **Compliance:** review noncompliant resources and document remediation or approved exceptions.

### Cost management

Tags and resource-group boundaries support cost allocation. Budget alerts provide early warning before spend exceeds agreed thresholds.

## Repository Contents

- `docs/` — screenshots captured from the implemented Azure environment
- `terraform/` — placeholder for the planned Terraform implementation
- `policies/` — placeholder for policy definitions and assignments
- `scripts/` — placeholder for Azure CLI and PowerShell automation
- `LICENSE` — MIT license

## Evidence

| Evidence | Demonstrates |
|---|---|
| `01-tenant-root-group.png` | Tenant root visibility |
| `02-mg-hierarchy.png` | Management-group hierarchy |
| `03-sub-under-workloads-mg.png` | Subscription placement |
| `04-resource-groups-list.png` | Resource-group organization |
| `05-rg-tags.png` | Resource tagging |
| `06-rbac-role-assignments.png` | Role assignments |
| `07-sp-app-registration.png` | Service principal/application registration |
| `08-policy-assignments.png` | Policy assignments |
| `09-policy-compliance.png` | Policy compliance |
| `10-budget-alert.png` | Cost-control alerting |

> Screenshots should contain no secrets, tenant identifiers, subscription identifiers, or personal data. Review evidence before sharing or reusing it.

## Validation Checklist

- [x] Management-group hierarchy documented
- [x] Subscription scope documented
- [x] Resource groups and tags evidenced
- [x] RBAC assignments evidenced
- [x] Azure Policy assignments evidenced
- [x] Policy compliance evidenced
- [x] Budget alert evidenced
- [ ] Terraform implementation added
- [ ] Policy definitions added as code
- [ ] PowerShell or Azure CLI automation added
- [ ] Automated validation workflow added
- [ ] Reproducible deployment and teardown instructions added

## Automation Roadmap

1. Add Terraform modules for management groups, resource groups, policy assignments, and RBAC.
2. Configure Azure Blob Storage for remote state with secure access controls.
3. Add policy definitions and assignments under `policies/`.
4. Add formatting, validation, and plan checks.
5. Add a reviewed deployment workflow after the code is tested.
6. Document deployment, verification, and teardown steps.

The unchecked items are roadmap work; they are not represented as completed functionality.

## Skills Demonstrated

Azure Governance · Management Groups · RBAC · Azure Policy · Identity and Access Management · Tagging · Cost Management · Technical Documentation

## Author

**Jubril Adams** — Azure Administrator | Hybrid Cloud | IAM  
[LinkedIn](https://www.linkedin.com/in/jubriladams) · [GitHub](https://github.com/Jubriladams78)
