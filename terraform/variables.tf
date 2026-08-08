variable "subscription_id" {
  description = "Azure subscription ID used for the portfolio lab. Supply it locally; do not commit it."
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", var.subscription_id))
    error_message = "subscription_id must be a valid Azure subscription GUID."
  }
}

variable "location" {
  description = "Primary Azure region for the governance lab."
  type        = string
  default     = "eastus"
}

variable "project_name" {
  description = "Short project identifier used in resource names and tags."
  type        = string
  default     = "jja-governance"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,24}$", var.project_name))
    error_message = "project_name must contain 3-24 lowercase letters, numbers, or hyphens."
  }
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test, or prod."
  }
}

variable "owner" {
  description = "Owner tag applied to managed resources."
  type        = string
  default     = "Jubril Adams"
}

variable "cost_center" {
  description = "Cost-center tag applied to managed resources."
  type        = string
  default     = "cloud-portfolio"
}

variable "allowed_locations" {
  description = "Azure regions allowed by the optional location policy."
  type        = list(string)
  default     = ["eastus", "centralus"]
}

variable "required_tags" {
  description = "Tags required by optional custom policy definitions."
  type        = set(string)
  default     = ["Environment", "Owner", "CostCenter", "ManagedBy"]
}

variable "enable_policy_assignments" {
  description = "Create and assign subscription-scope custom policies. Requires Resource Policy Contributor or Owner."
  type        = bool
  default     = false
}

variable "enable_budget" {
  description = "Create a subscription budget. Set contact emails before enabling."
  type        = bool
  default     = false
}

variable "budget_amount" {
  description = "Monthly portfolio budget in the subscription billing currency."
  type        = number
  default     = 20

  validation {
    condition     = var.budget_amount > 0
    error_message = "budget_amount must be greater than zero."
  }
}

variable "budget_contact_emails" {
  description = "Verified email addresses that receive budget notifications. Keep real addresses in the ignored tfvars file."
  type        = list(string)
  default     = []
}
