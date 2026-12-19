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

variable "k8s_namespace" {
  type        = string
  default     = "shoppulse"
}

variable "service_accounts" {
  type        = map(string)
  default = {
    api         = "backend API"
    worker      = "KEDA worker"
    "front-end" = "web UI"
  }
}

variable "node_count" {
  type        = number
  default     = 1
}

variable "node_vm_size" {
  type        = string
  default     = "Standard_B4s_v2"
}
