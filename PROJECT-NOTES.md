# Project 1 Coaching Notes

## Business problem

An organization needs consistent resource organization, ownership tags, location controls, cost alerts, and repeatable provisioning across an Azure subscription.

## Solution

The Terraform foundation creates three purpose-aligned resource groups and optionally adds subscription-level tag policies, an allowed-location policy, and cost notifications. Remote state is isolated in a dedicated storage account. GitHub Actions performs credential-free formatting and configuration validation.

## First interview explanation

“I separated shared Terraform state from managed workload resources, applied consistent ownership and cost tags, and made higher-risk subscription policies optional. This allowed me to validate and deploy the resource-group foundation first, then introduce policy and budget controls through a separate reviewed plan. The CI workflow checks formatting and configuration without requiring Azure credentials.”

## Key decisions to defend

- Remote state is stored separately so workload destruction cannot remove the state backend.
- Policy assignments default to disabled because Contributor alone cannot always create them.
- Budget notifications default to disabled until a local contact email is supplied.
- `.tfvars`, backend configuration, state, and plan files are excluded from Git.
- The deployment begins with resource groups to keep the first change small and reviewable.

## Practice questions

1. Why should Terraform state be remote and protected?
2. Why are policy definitions and assignments separate resources?
3. What is the difference between an actual and forecasted budget alert?
4. Why should a Terraform plan be saved and reviewed before apply?
5. Which Azure role is needed to assign policies at subscription scope?
