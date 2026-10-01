output "name_servers" {
  value       = azurerm_dns_zone.this.name_servers
  description = "Set these as the NS records for dns_zone_name at the registrar. Until then the zone is not on the public internet."
}

output "fqdn" {
  value       = trimsuffix(azurerm_dns_a_record.apex.fqdn, ".")
  description = "Hostname used in k8s/ingress.yaml and in the TLS certificate."
}

output "app_gateway_public_ip" {
  value = data.azurerm_public_ip.appgw.ip_address
}
