locals {
  resource_group_name = data.terraform_remote_state.base.outputs.resource_group_name
  location            = data.terraform_remote_state.base.outputs.resource_group_location
  pe_subnet_id        = data.terraform_remote_state.network.outputs.subnet_ids["pe"].resource_id
  vnet_id             = data.terraform_remote_state.network.outputs.virtual_network_id
  key_vault_id        = data.terraform_remote_state.keyvault.outputs.key_vault_id
}

# Password generated in security/keyvault (random_password -> secret "postgres-password")
data "azurerm_key_vault_secret" "postgres_password" {
  name         = "postgres-password"
  key_vault_id = local.key_vault_id
}

resource "azurerm_private_dns_zone" "postgresql" {
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = local.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "postgresql" {
  name                  = "${lower(var.project_name)}-pgsql-dns-link"
  resource_group_name   = local.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.postgresql.name
  virtual_network_id    = local.vnet_id
}

module "postgresql" {
  source  = "Azure/avm-res-dbforpostgresql-flexibleserver/azurerm"
  version = "0.1.4"

  name                = "${lower(var.project_name)}-pgsql"
  location            = local.location
  resource_group_name = local.resource_group_name

  administrator_login    = var.administrator_login
  administrator_password = data.azurerm_key_vault_secret.postgres_password.value

  server_version = var.server_version
  sku_name       = var.sku_name
  storage_mb     = var.storage_mb
  zone           = "1"

  public_network_access_enabled = false
  high_availability             = null

  # Private endpoint in pe-subnet. Do not set delegated_subnet_id:
  # Flexible Server cannot use VNet injection and a private endpoint together.
  private_endpoints = {
    primary = {
      subnet_resource_id            = local.pe_subnet_id
      private_dns_zone_resource_ids = [azurerm_private_dns_zone.postgresql.id]
    }
  }

  backup_retention_days        = 7
  geo_redundant_backup_enabled = false

  databases = {
    app = {
      name      = var.database_name
      charset   = "UTF8"
      collation = "en_US.utf8"
    }
  }

  tags = {
    project     = var.project_name
    environment = var.environment
  }
}

# Full URL for the app. The password secret stays separate; this one is what the pod reads.
resource "azurerm_key_vault_secret" "database_url" {
  name = "database-url"
  value = format(
    "postgresql+asyncpg://%s:%s@%s:5432/%s?ssl=require",
    var.administrator_login,
    urlencode(data.azurerm_key_vault_secret.postgres_password.value),
    module.postgresql.fqdn,
    var.database_name,
  )
  key_vault_id = local.key_vault_id
}

resource "azurerm_role_assignment" "api_database_url" {
  scope                            = azurerm_key_vault_secret.database_url.resource_versionless_id
  role_definition_name             = "Key Vault Secrets User"
  principal_id                     = data.terraform_remote_state.identity.outputs.api_principal_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "worker_database_url" {
  scope                            = azurerm_key_vault_secret.database_url.resource_versionless_id
  role_definition_name             = "Key Vault Secrets User"
  principal_id                     = data.terraform_remote_state.identity.outputs.worker_principal_id
  skip_service_principal_aad_check = true
}
