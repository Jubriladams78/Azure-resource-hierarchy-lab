locals {
  resource_groups = {
    core = {
      suffix  = "core"
      purpose = "Governance, monitoring, and shared services"
    }
    network = {
      suffix  = "network"
      purpose = "Virtual networking and connectivity"
    }
    compute = {
      suffix  = "compute"
      purpose = "Compute and application workloads"
    }
  }

  common_tags = {
    Environment = var.environment
    Owner       = var.owner
    CostCenter  = var.cost_center
    ManagedBy   = "Terraform"
    Project     = var.project_name
  }

  budget_start_date = formatdate("YYYY-MM-01'T'00:00:00'Z'", plantimestamp())
}
