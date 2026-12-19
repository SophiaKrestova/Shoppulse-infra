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

variable "administrator_login" {
  type        = string
}

variable "server_version" {
  type        = string
  default     = "16"
}

variable "sku_name" {
  type        = string
  default     = "GP_Standard_D2s_v3"
}

variable "storage_mb" {
  type        = number
  default     = 32768
}

variable "database_name" {
  type        = string
  default     = "shoppulse"
}
