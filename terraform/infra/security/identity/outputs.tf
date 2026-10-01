output "api_identity_id" {
  value = module.api_identity.resource_id
}

output "api_client_id" {
  description = "api ServiceAccount annotation azure.workload.identity/client-id"
  value       = module.api_identity.client_id
}

output "api_principal_id" {
  value = module.api_identity.principal_id
}

output "worker_identity_id" {
  value = module.worker_identity.resource_id
}

output "worker_client_id" {
  description = "worker ServiceAccount annotation azure.workload.identity/client-id"
  value       = module.worker_identity.client_id
}

output "worker_principal_id" {
  value = module.worker_identity.principal_id
}

output "keda_identity_id" {
  value = module.keda_identity.resource_id
}

output "keda_client_id" {
  description = "KEDA TriggerAuthentication identityId"
  value       = module.keda_identity.client_id
}

output "keda_principal_id" {
  value = module.keda_identity.principal_id
}

output "gha_client_id" {
  description = "GitHub Actions variable AZURE_CLIENT_ID"
  value       = module.gha_identity.client_id
}

output "gha_principal_id" {
  description = "Principal for AcrPush on the ACR stack"
  value       = module.gha_identity.principal_id
}
