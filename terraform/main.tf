resource "azurerm_resource_group" "governance" {
  for_each = local.resource_groups

  name     = "rg-${var.project_name}-${each.value.suffix}-${var.environment}"
  location = var.location

  tags = merge(local.common_tags, {
    Purpose = each.value.purpose
  })
}

resource "azurerm_policy_definition" "require_tag" {
  for_each = var.enable_policy_assignments ? var.required_tags : toset([])

  name         = "${var.project_name}-require-${lower(each.value)}"
  policy_type  = "Custom"
  mode         = "All"
  display_name = "Require the ${each.value} tag"
  description  = "Denies resources that do not contain the required ${each.value} tag."

  metadata = jsonencode({
    category = "Tags"
    version  = "1.0.0"
    source   = "Jubril Adams Azure governance portfolio"
  })

  policy_rule = templatefile("${path.module}/../policies/require-tag.json.tftpl", {
    tag_name = each.value
  })
}

resource "azurerm_subscription_policy_assignment" "require_tag" {
  for_each = azurerm_policy_definition.require_tag

  name                 = "require-${lower(each.key)}"
  subscription_id      = "/subscriptions/${var.subscription_id}"
  policy_definition_id = each.value.id
  display_name         = "Require the ${each.key} tag"
  description          = "Subscription assignment for the ${each.key} tag requirement."
  enforce              = true
}

resource "azurerm_policy_definition" "allowed_locations" {
  count = var.enable_policy_assignments ? 1 : 0

  name         = "${var.project_name}-allowed-locations"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Allow approved Azure locations"
  description  = "Restricts resource deployments to the approved portfolio regions."

  metadata = jsonencode({
    category = "General"
    version  = "1.0.0"
    source   = "Jubril Adams Azure governance portfolio"
  })

  parameters = jsonencode({
    allowedLocations = {
      type = "Array"
      metadata = {
        displayName = "Allowed locations"
        description = "Azure regions approved for resource deployment."
      }
      defaultValue = var.allowed_locations
    }
  })

  policy_rule = file("${path.module}/../policies/allowed-locations.json")
}

resource "azurerm_subscription_policy_assignment" "allowed_locations" {
  count = var.enable_policy_assignments ? 1 : 0

  name                 = "allowed-locations"
  subscription_id      = "/subscriptions/${var.subscription_id}"
  policy_definition_id = azurerm_policy_definition.allowed_locations[0].id
  display_name         = "Allow approved Azure locations"
  description          = "Subscription assignment restricting deployments to approved regions."
  enforce              = true

  parameters = jsonencode({
    allowedLocations = {
      value = var.allowed_locations
    }
  })
}

resource "azurerm_consumption_budget_subscription" "portfolio" {
  count = var.enable_budget ? 1 : 0

  name            = "${var.project_name}-${var.environment}-monthly-budget"
  subscription_id = "/subscriptions/${var.subscription_id}"
  amount          = var.budget_amount
  time_grain      = "Monthly"

  time_period {
    start_date = local.budget_start_date
  }

  notification {
    enabled        = true
    threshold      = 50
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = var.budget_contact_emails
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    threshold_type = "Forecasted"
    contact_emails = var.budget_contact_emails
  }

  lifecycle {
    precondition {
      condition     = length(var.budget_contact_emails) > 0
      error_message = "Set at least one budget_contact_emails value before enable_budget = true."
    }
  }
}
