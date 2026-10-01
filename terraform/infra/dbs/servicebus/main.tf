locals {
  resource_group_name = data.terraform_remote_state.base.outputs.resource_group_name
  location            = data.terraform_remote_state.base.outputs.resource_group_location
  pe_subnet_id        = data.terraform_remote_state.network.outputs.subnet_ids["pe"].resource_id
  vnet_id             = data.terraform_remote_state.network.outputs.virtual_network_id
}

resource "azurerm_private_dns_zone" "servicebus" {
  name                = "privatelink.servicebus.windows.net"
  resource_group_name = local.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "servicebus" {
  name                  = "${lower(var.project_name)}-sb-dns-link"
  resource_group_name   = local.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.servicebus.name
  virtual_network_id    = local.vnet_id
}

module "servicebus" {
  source  = "Azure/avm-res-servicebus-namespace/azurerm"
  version = "0.4.0"

  name                = "${lower(var.project_name)}-messaging"
  location            = local.location
  resource_group_name = local.resource_group_name

  sku      = var.sku
  capacity = var.capacity

  public_network_access_enabled = false

  private_endpoints = {
    primary = {
      subnet_resource_id            = local.pe_subnet_id
      private_dns_zone_resource_ids = [azurerm_private_dns_zone.servicebus.id]
    }
  }

  queues = {
    (var.queue_name) = {
      max_size_in_megabytes = 1024
    }
  }

  tags = {
    project     = var.project_name
    environment = var.environment
  }
}

# Real connection string into Key Vault (overwrites placeholder if any)
resource "azurerm_key_vault_secret" "servicebus_connection_string" {
  name         = "servicebus-connection-string"
  value        = module.servicebus.resource.default_primary_connection_string
  key_vault_id = data.terraform_remote_state.keyvault.outputs.key_vault_id
}

resource "azurerm_role_assignment" "api_servicebus_connection" {
  scope                            = azurerm_key_vault_secret.servicebus_connection_string.resource_versionless_id
  role_definition_name             = "Key Vault Secrets User"
  principal_id                     = data.terraform_remote_state.identity.outputs.api_principal_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "worker_servicebus_connection" {
  scope                            = azurerm_key_vault_secret.servicebus_connection_string.resource_versionless_id
  role_definition_name             = "Key Vault Secrets User"
  principal_id                     = data.terraform_remote_state.identity.outputs.worker_principal_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "keda_queue_receiver" {
  scope                            = module.servicebus.resource_id
  role_definition_name             = "Azure Service Bus Data Receiver"
  principal_id                     = data.terraform_remote_state.identity.outputs.keda_principal_id
  skip_service_principal_aad_check = true
}
