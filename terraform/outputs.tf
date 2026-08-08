output "resource_groups" {
  description = "Resource groups created by the governance foundation."
  value = {
    for key, resource_group in azurerm_resource_group.governance : key => {
      id       = resource_group.id
      name     = resource_group.name
      location = resource_group.location
    }
  }
}

output "policy_definition_ids" {
  description = "Custom policy definition IDs when policy deployment is enabled."
  value = merge(
    { for key, definition in azurerm_policy_definition.require_tag : "require_${lower(key)}" => definition.id },
    var.enable_policy_assignments ? { allowed_locations = azurerm_policy_definition.allowed_locations[0].id } : {}
  )
}

output "budget_name" {
  description = "Subscription budget name when budget deployment is enabled."
  value       = var.enable_budget ? azurerm_consumption_budget_subscription.portfolio[0].name : null
}

output "deployment_identity" {
  description = "Object ID used by the authenticated Azure CLI identity."
  value       = data.azurerm_client_config.current.object_id
}
