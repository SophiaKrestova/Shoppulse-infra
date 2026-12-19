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

variable "vm_size" {
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  type        = string
  default     = "azureuser"

  validation {
    condition     = var.admin_username != "root"
    error_message = "admin_username must be a normal user, not root."
  }
}

variable "admin_ssh_public_key" {
  type        = string

  validation {
    condition     = can(regex("^(ssh-ed25519|ssh-rsa) AAAA", var.admin_ssh_public_key))
    error_message = "admin_ssh_public_key must be an ssh-ed25519 or ssh-rsa public key."
  }
}
