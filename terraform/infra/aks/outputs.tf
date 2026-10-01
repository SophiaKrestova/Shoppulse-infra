output "cluster_id" {
  value = azurerm_kubernetes_cluster.this.id
}

output "cluster_name" {
  value = azurerm_kubernetes_cluster.this.name
}

output "node_resource_group" {
  description = "Holds the add-on Application Gateway and its public IP."
  value       = azurerm_kubernetes_cluster.this.node_resource_group
}

output "app_gateway_name" {
  value = "${lower(var.project_name)}-appgw"
}

output "oidc_issuer_url" {
  description = "Used by Federated Identity Credentials"
  value       = azurerm_kubernetes_cluster.this.oidc_issuer_url
}

output "kubelet_identity_object_id" {
  value = azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id
}

output "api_client_id" {
  description = "api ServiceAccount annotation azure.workload.identity/client-id"
  value       = data.terraform_remote_state.identity.outputs.api_client_id
}

output "worker_client_id" {
  description = "worker ServiceAccount annotation azure.workload.identity/client-id"
  value       = data.terraform_remote_state.identity.outputs.worker_client_id
}

output "keda_client_id" {
  description = "KEDA TriggerAuthentication identityId"
  value       = data.terraform_remote_state.identity.outputs.keda_client_id
}

output "acr_login_server" {
  description = "Target registry for image push/pull (null until acr stack is applied)"
  value       = try(data.terraform_remote_state.acr.outputs.acr_login_server, null)
}

output "federated_credentials" {
  value = {
    for k, v in azurerm_federated_identity_credential.workloads : k => {
      name    = v.name
      subject = v.subject
    }
  }
}
