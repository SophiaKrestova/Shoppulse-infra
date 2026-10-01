locals {
  resource_group_name = data.terraform_remote_state.base.outputs.resource_group_name
  node_resource_group = data.terraform_remote_state.aks.outputs.node_resource_group
  gateway_name        = data.terraform_remote_state.aks.outputs.app_gateway_name

  tags = {
    project     = var.project_name
    environment = var.environment
  }
}

# The add-on creates shoppulse-appgw in the node resource group, not in ShopPulse-ResGroup.
data "azurerm_application_gateway" "this" {
  name                = local.gateway_name
  resource_group_name = local.node_resource_group
}

locals {
  public_frontends = [
    for fe in data.azurerm_application_gateway.this.frontend_ip_configuration : fe
    if try(fe.public_ip_address_id, "") != ""
  ]
  appgw_pip_id = local.public_frontends[0].public_ip_address_id
  appgw_pip_name = element(
    split("/", local.appgw_pip_id),
    length(split("/", local.appgw_pip_id)) - 1,
  )
}

data "azurerm_public_ip" "appgw" {
  name                = local.appgw_pip_name
  resource_group_name = local.node_resource_group
}

resource "azurerm_dns_zone" "this" {
  name                = var.dns_zone_name
  resource_group_name = local.resource_group_name

  tags = local.tags
}

# Apex of this zone. If the zone is shop.yourdomain.com, this record is that hostname.
resource "azurerm_dns_a_record" "apex" {
  name                = "@"
  zone_name           = azurerm_dns_zone.this.name
  resource_group_name = local.resource_group_name
  ttl                 = 300
  records             = [data.azurerm_public_ip.appgw.ip_address]

  tags = local.tags
}
