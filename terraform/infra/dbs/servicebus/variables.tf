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

variable "sku" {
  type        = string
  default     = "Standard"
}

variable "capacity" {
  type        = number
  default     = 0
}

variable "queue_name" {
  type        = string
  default     = "sales-events"
}
