output "name_servers" {
  value       = azurerm_dns_zone.this.name_servers
}

output "fqdn" {
  value       = trimsuffix(azurerm_dns_a_record.apex.fqdn, ".")
}

output "app_gateway_public_ip" {
  value = data.azurerm_public_ip.appgw.ip_address
}
