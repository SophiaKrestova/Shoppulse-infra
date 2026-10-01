locals {
  resource_group_name = data.terraform_remote_state.base.outputs.resource_group_name
  location            = data.terraform_remote_state.base.outputs.resource_group_location
  pe_subnet_id        = data.terraform_remote_state.network.outputs.subnet_ids["pe"].resource_id
  vnet_id             = data.terraform_remote_state.network.outputs.virtual_network_id
  # Sweden Central has no Managed Redis capacity right now
  redis_location = "norwayeast"
}

resource "azurerm_private_dns_zone" "redis" {
  name                = "privatelink.redis.azure.net"
  resource_group_name = local.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "redis" {
  name                  = "${lower(var.project_name)}-redis-dns-link"
  resource_group_name   = local.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.redis.name
  virtual_network_id    = local.vnet_id
}

resource "azurerm_managed_redis" "this" {
  name                = "${lower(var.project_name)}-redis"
  location            = local.redis_location
  resource_group_name = local.resource_group_name

  sku_name                  = "Balanced_B0"
  high_availability_enabled = false
  public_network_access     = "Disabled"

  default_database {
    access_keys_authentication_enabled = true
    client_protocol                    = "Encrypted"
    clustering_policy                  = "EnterpriseCluster"
    eviction_policy                    = "AllKeysLRU"
  }

  tags = {
    project     = var.project_name
    environment = var.environment
  }
}

resource "azurerm_private_endpoint" "redis" {
  name                = "pe-${lower(var.project_name)}-redis"
  location            = local.location
  resource_group_name = local.resource_group_name
  subnet_id           = local.pe_subnet_id

  private_service_connection {
    name                           = "pse-${lower(var.project_name)}-redis"
    private_connection_resource_id = azurerm_managed_redis.this.id
    is_manual_connection           = false
    subresource_names              = ["redisEnterprise"]
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.redis.id]
  }
}

# Full URL for the app. The access key is the one Managed Redis generates, not the random KV password.
resource "azurerm_key_vault_secret" "redis_url" {
  name = "redis-url"
  value = format(
    "rediss://:%s@%s:%s/0",
    urlencode(azurerm_managed_redis.this.default_database[0].primary_access_key),
    azurerm_managed_redis.this.hostname,
    azurerm_managed_redis.this.default_database[0].port,
  )
  key_vault_id = data.terraform_remote_state.keyvault.outputs.key_vault_id
}

resource "azurerm_role_assignment" "api_redis_url" {
  scope                            = azurerm_key_vault_secret.redis_url.resource_versionless_id
  role_definition_name             = "Key Vault Secrets User"
  principal_id                     = data.terraform_remote_state.identity.outputs.api_principal_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "worker_redis_url" {
  scope                            = azurerm_key_vault_secret.redis_url.resource_versionless_id
  role_definition_name             = "Key Vault Secrets User"
  principal_id                     = data.terraform_remote_state.identity.outputs.worker_principal_id
  skip_service_principal_aad_check = true
}
