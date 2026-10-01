locals {
  resource_group_name = data.terraform_remote_state.base.outputs.resource_group_name
  location            = data.terraform_remote_state.base.outputs.resource_group_location
  ops_subnet_id       = data.terraform_remote_state.network.outputs.subnet_ids["ops"].resource_id
  workspace_id        = data.terraform_remote_state.monitoring.outputs.log_analytics_workspace_id

  tags = {
    project     = var.project_name
    environment = var.environment
    purpose     = "test-vm"
  }
}

resource "azurerm_monitor_data_collection_endpoint" "this" {
  name                = "shoppulse-ops-dce"
  resource_group_name = local.resource_group_name
  location            = local.location

  tags = local.tags
}

resource "azurerm_monitor_data_collection_rule" "this" {
  name                        = "shoppulse-ops-dcr"
  resource_group_name         = local.resource_group_name
  location                    = local.location
  data_collection_endpoint_id = azurerm_monitor_data_collection_endpoint.this.id

  destinations {
    log_analytics {
      workspace_resource_id = local.workspace_id
      name                  = "law"
    }

    azure_monitor_metrics {
      name = "azure-metrics"
    }
  }

  data_flow {
    streams      = ["Microsoft-Perf", "Microsoft-Syslog"]
    destinations = ["law"]
  }

  data_flow {
    streams      = ["Microsoft-InsightsMetrics"]
    destinations = ["azure-metrics"]
  }

  data_sources {
    performance_counter {
      name                          = "ops-perf"
      streams                       = ["Microsoft-Perf", "Microsoft-InsightsMetrics"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "\\Processor Information(_Total)\\% Processor Time",
        "\\Memory\\Available Bytes",
        "\\LogicalDisk(_Total)\\Disk Transfers/sec",
        "\\Network Interface(*)\\Bytes Total/sec",
      ]
    }

    syslog {
      name           = "ops-syslog"
      streams        = ["Microsoft-Syslog"]
      facility_names = ["auth", "authpriv", "daemon", "kern", "syslog"]
      log_levels     = ["Info", "Notice", "Warning", "Error", "Critical", "Alert", "Emergency"]
    }
  }

  tags = local.tags
}

resource "azurerm_role_assignment" "metrics_publisher" {
  scope                            = azurerm_monitor_data_collection_rule.this.id
  role_definition_name             = "Monitoring Metrics Publisher"
  principal_id                     = azurerm_linux_virtual_machine.this.identity[0].principal_id
  skip_service_principal_aad_check = true
}

resource "azurerm_monitor_data_collection_rule_association" "vm" {
  name                    = "shoppulse-ops-vm"
  target_resource_id      = azurerm_linux_virtual_machine.this.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.this.id
}

resource "azurerm_virtual_machine_extension" "ama" {
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.this.id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true

  depends_on = [
    azurerm_role_assignment.metrics_publisher,
    azurerm_monitor_data_collection_rule_association.vm,
  ]

  tags = local.tags
}

resource "azurerm_monitor_metric_alert" "vm_cpu" {
  name                = "shoppulse-ops-cpu-high"
  resource_group_name = local.resource_group_name
  scopes              = [azurerm_linux_virtual_machine.this.id]
  description         = "Average CPU on the test VM is above 80 percent."
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = data.terraform_remote_state.monitoring.outputs.action_group_id
  }

  tags = local.tags
}
