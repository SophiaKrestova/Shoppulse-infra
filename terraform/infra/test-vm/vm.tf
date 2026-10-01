resource "azurerm_linux_virtual_machine" "this" {
  name                            = "shoppulse-ops-vm"
  resource_group_name             = local.resource_group_name
  location                        = local.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.this.id]
  provision_vm_agent              = true

  admin_ssh_key {
    username   = var.admin_username
    public_key = chomp(var.admin_ssh_public_key)
  }

  os_disk {
    name                 = "shoppulse-ops-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  identity {
    type = "SystemAssigned"
  }

  tags = local.tags
}
