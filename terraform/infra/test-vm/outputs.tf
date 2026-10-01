output "resource_group_name" {
  value       = local.resource_group_name
  description = "ShopPulse resource group. Do not delete the group to remove only this VM."
}

output "public_ip_address" {
  value       = azurerm_public_ip.this.ip_address
  description = "Address used in the laptop SSH config."
}

output "ssh_command" {
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.this.ip_address}"
  description = "Key path comes from ~/.ssh/config. Password login is disabled."
}
