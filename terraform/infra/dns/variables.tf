variable "subscription_id" {
  type = string
}

variable "resource_group_location" {
  type = string
}

variable "project_name" {
  type    = string
  default = "ShopPulse"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "dns_zone_name" {
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]*\\.[a-z]{2,}$", var.dns_zone_name)) && !endswith(var.dns_zone_name, "example.com")
    error_message = "dns_zone_name must be a real domain you control, not example.com."
  }
}
