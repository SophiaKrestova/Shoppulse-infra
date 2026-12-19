output "resource_group_name" {
  value       = local.resource_group_name
}

output "public_ip_address" {
  value       = azurerm_public_ip.this.ip_address
}

output "ssh_command" {
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.this.ip_address}"
}
