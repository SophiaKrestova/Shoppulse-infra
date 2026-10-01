locals {
  resource_group_name = data.terraform_remote_state.base.outputs.resource_group_name
  location            = data.terraform_remote_state.base.outputs.resource_group_location

  tags = {
    project     = var.project_name
    environment = var.environment
    purpose     = "monitoring"
  }
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = "shoppulseskmonlaw01"
  resource_group_name = local.resource_group_name
  location            = local.location
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = local.tags
}

resource "azurerm_monitor_diagnostic_setting" "activity" {
  name                       = "shoppulse-activity"
  target_resource_id         = "/subscriptions/${var.subscription_id}"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category = "Administrative"
  }
}

resource "azurerm_monitor_action_group" "ops" {
  name                = "shoppulse-ops-ag"
  resource_group_name = local.resource_group_name
  short_name          = "spmon"

  email_receiver {
    name                    = "operator"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }

  tags = local.tags
}
