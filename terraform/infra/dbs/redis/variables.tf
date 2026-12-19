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

variable "sku_name" {
  type        = string
  default     = "Balanced_B0"
}

variable "high_availability_enabled" {
  type    = bool
  default = false
}
