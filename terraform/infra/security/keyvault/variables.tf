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

variable "key_vault_name" {
  type        = string
}

variable "deployer_ip" {
  type        = string
  default     = ""

  validation {
    condition     = var.deployer_ip == "" || can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}/32$", var.deployer_ip)) && var.deployer_ip != "0.0.0.0/0"
    error_message = "deployer_ip must be empty or a single address such as 203.0.113.10/32."
  }
}
