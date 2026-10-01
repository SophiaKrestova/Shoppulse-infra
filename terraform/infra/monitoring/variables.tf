variable "alert_email" {
  type        = string
  description = "Address for Azure Monitor alerts. Not a secret, but keep it in terraform.tfvars."

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.alert_email))
    error_message = "alert_email must look like an email address."
  }
}
