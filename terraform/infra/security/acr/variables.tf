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

variable "acr_name" {
  type        = string
}

variable "sku" {
  type        = string
  default     = "Premium"
}
