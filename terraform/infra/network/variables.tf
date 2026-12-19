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

variable "vnet_address_space" {
  type        = string
  default     = "10.0.0.0/16"
}

variable "ops_ssh_source_cidr" {
  type        = string

  validation {
    condition     = can(cidrhost(var.ops_ssh_source_cidr, 0)) && var.ops_ssh_source_cidr != "0.0.0.0/0" && var.ops_ssh_source_cidr != "::/0"
    error_message = "ops_ssh_source_cidr must be a host CIDR such as 203.0.113.10/32."
  }
}
