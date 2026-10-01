variable "k8s_namespace" {
  type        = string
  description = "Kubernetes namespace for ShopPulse workloads"
  default     = "shoppulse"
}

variable "service_accounts" {
  type        = map(string)
  description = "SA name -> description; each gets a Federated Identity Credential"
  default = {
    api         = "backend API"
    worker      = "KEDA worker"
    "front-end" = "web UI"
  }
}

variable "node_count" {
  type        = number
  default     = 1
  description = "Default pool is one B4s_v2. A second B4 is usually blocked by Students vCPU quota; if shoppulse pods stay Pending with Too many pods, add a B2s_v2 user pool (2 vCPU leftover)."
}

variable "node_vm_size" {
  type        = string
  description = "B2s_v2 (2 vCPU) could not schedule the worker last time (Insufficient cpu). B4s_v2 is 4 vCPU / 16 GiB. Fallback: Standard_B2s_v2 with node_count = 2."
  default     = "Standard_B4s_v2"
}
