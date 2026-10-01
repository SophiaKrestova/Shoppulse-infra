resource "azurerm_public_ip" "this" {
  name                = "shoppulse-ops-pip"
  resource_group_name = local.resource_group_name
  location            = local.location
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = local.tags
}

resource "azurerm_network_interface" "this" {
  name                = "shoppulse-ops-nic"
  resource_group_name = local.resource_group_name
  location            = local.location

  ip_configuration {
    name                          = "primary"
    subnet_id                     = local.ops_subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.this.id
  }

  tags = local.tags
}
