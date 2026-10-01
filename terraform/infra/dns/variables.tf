variable "dns_zone_name" {
  type        = string
  description = "Public DNS zone, for example shop.yourdomain.com. You must own the parent domain and delegate this zone to Azure DNS."

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]*\\.[a-z]{2,}$", var.dns_zone_name)) && !endswith(var.dns_zone_name, "example.com")
    error_message = "dns_zone_name must be a real domain you control, not example.com."
  }
}
