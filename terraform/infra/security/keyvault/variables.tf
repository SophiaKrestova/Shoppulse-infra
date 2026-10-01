variable "key_vault_name" {
  type        = string
  description = "3-24 chars, globally unique — set in env/keyvault.tfvars"
}

variable "deployer_ip" {
  type        = string
  default     = ""
  description = "Optional /32 of the laptop running Terraform. Empty keeps the vault private. Clear it and apply again after secrets are written."

  validation {
    condition     = var.deployer_ip == "" || can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}/32$", var.deployer_ip)) && var.deployer_ip != "0.0.0.0/0"
    error_message = "deployer_ip must be empty or a single address such as 203.0.113.10/32."
  }
}
