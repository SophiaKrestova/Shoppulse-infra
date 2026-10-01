variable "vnet_address_space" {
  type        = string
  description = "CIDR for the ShopPulse virtual network"
  default     = "10.0.0.0/16"
}

variable "ops_ssh_source_cidr" {
  type        = string
  description = "Operator public IP as a /32. SSH to ops-subnet is allowed only from this address. Set it in ops.auto.tfvars."

  validation {
    condition     = can(cidrhost(var.ops_ssh_source_cidr, 0)) && var.ops_ssh_source_cidr != "0.0.0.0/0" && var.ops_ssh_source_cidr != "::/0"
    error_message = "ops_ssh_source_cidr must be a host CIDR such as 203.0.113.10/32."
  }
}
