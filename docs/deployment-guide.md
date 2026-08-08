# Deployment Guide

## Safety boundary

This project starts with three tagged resource groups. Subscription policies and the budget are disabled by default because they require additional permissions and configuration. Enable them only after the resource-group plan is understood and approved.

Never commit `terraform.tfvars`, `backend.hcl`, state files, plan files, access tokens, subscription IDs, tenant IDs, or personal contact information.

## 1. Authenticate and verify the subscription

```powershell
az login
az account show --query "{Subscription:name, State:state, Tenant:tenantDisplayName}" --output table
```

Set the intended subscription locally:

```powershell
az account set --subscription '<your-subscription-id>'
```

## 2. Create remote state storage

Run from the repository root:

```powershell
pwsh ./scripts/bootstrap-state.ps1 -SubscriptionId '<your-subscription-id>' -WhatIf
pwsh ./scripts/bootstrap-state.ps1 -SubscriptionId '<your-subscription-id>'
```

Copy `terraform/environments/dev/backend.hcl.example` to `backend.hcl` and replace the storage-account placeholder with the output from the script.

## 3. Create local variable values

```powershell
Copy-Item ./terraform/terraform.tfvars.example ./terraform/terraform.tfvars
```

Replace the sample subscription GUID. Keep policies and the budget disabled for the first deployment.

## 4. Validate locally

```powershell
pwsh ./scripts/validate.ps1
```

## 5. Initialize the remote backend

```powershell
Set-Location ./terraform
terraform init -backend-config="./environments/dev/backend.hcl"
```

## 6. Review the execution plan

```powershell
terraform plan -out governance.tfplan
terraform show governance.tfplan
```

Expected first deployment: three Azure resource groups with common governance tags. Do not apply if the plan shows unexpected changes or deletions.

## 7. Apply deliberately

```powershell
terraform apply governance.tfplan
```

## 8. Validate in Azure

```powershell
az group list --query "[?contains(name, 'jja-governance')].{Name:name, Location:location, ManagedBy:tags.ManagedBy}" --output table
```

Capture sanitized evidence that shows resource names, regions, and tags without exposing subscription or tenant identifiers.

## 9. Enable controls separately

After confirming permissions:

1. Set `enable_policy_assignments = true` only if the account has Resource Policy Contributor or Owner.
2. Add a local email address and set `enable_budget = true` to create the subscription budget.
3. Run a new plan and review every policy and budget resource before applying.

## 10. Clean up

```powershell
pwsh ./scripts/destroy.ps1
```

The remote-state storage is intentionally separate and is not destroyed by the Terraform configuration. Delete it manually only after confirming the state is no longer needed.
