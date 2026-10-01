variable "vm_size" {
  type        = string
  description = "Burstable size for the test VM. Use Standard_B2s_v2 if B1s is unavailable."
  default     = "Standard_B1s"
}

variable "admin_username" {
  type        = string
  description = "Non-root Linux account. Ubuntu images put this user in the sudo group."
  default     = "azureuser"

  validation {
    condition     = var.admin_username != "root"
    error_message = "admin_username must be a normal user, not root."
  }
}

variable "admin_ssh_public_key" {
  type        = string
  description = "OpenSSH public key only. The private key stays on the laptop."

  validation {
    condition     = can(regex("^(ssh-ed25519|ssh-rsa) AAAA", var.admin_ssh_public_key))
    error_message = "admin_ssh_public_key must be an ssh-ed25519 or ssh-rsa public key."
  }
}
