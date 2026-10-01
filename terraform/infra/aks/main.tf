locals {
  resource_group_name = data.terraform_remote_state.base.outputs.resource_group_name
  location            = data.terraform_remote_state.base.outputs.resource_group_location
  aks_subnet_id       = data.terraform_remote_state.network.outputs.subnet_ids["aks"].resource_id
  appgw_subnet_id     = data.terraform_remote_state.network.outputs.subnet_ids["appgw"].resource_id
}

resource "azurerm_kubernetes_cluster" "this" {
  name                = "${lower(var.project_name)}-aks"
  location            = local.location
  resource_group_name = local.resource_group_name
  dns_prefix          = "${lower(var.project_name)}-aks"

  default_node_pool {
    name           = "default"
    vm_size        = var.node_vm_size
    vnet_subnet_id = local.aks_subnet_id
    node_count     = var.node_count
  }

  identity {
    type = "SystemAssigned"
  }

  workload_identity_enabled = true
  oidc_issuer_enabled       = true
  azure_policy_enabled      = true

  workload_autoscaler_profile {
    keda_enabled = true
  }

  # Mounts Key Vault secrets into pods that use a SecretProviderClass.
  key_vault_secrets_provider {
    secret_rotation_enabled  = true
    secret_rotation_interval = "2m"
  }

  network_profile {
    network_plugin = "azure"
    network_policy = "azure"
    outbound_type  = "loadBalancer"
    service_cidr   = "10.1.0.0/16"
    dns_service_ip = "10.1.0.10"
  }

  ingress_application_gateway {
    gateway_name = "${lower(var.project_name)}-appgw"
    subnet_id    = local.appgw_subnet_id
  }

  # Container Insights: node and container logs/metrics to the shared workspace.
  oms_agent {
    log_analytics_workspace_id      = data.terraform_remote_state.monitoring.outputs.log_analytics_workspace_id
    msi_auth_for_monitoring_enabled = true
  }

  tags = {
    project     = var.project_name
    environment = var.environment
  }
}

resource "azurerm_federated_identity_credential" "workloads" {
  for_each = {
    api    = data.terraform_remote_state.identity.outputs.api_identity_id
    worker = data.terraform_remote_state.identity.outputs.worker_identity_id
  }

  name                = "${lower(var.project_name)}-${each.key}-fic"
  resource_group_name = local.resource_group_name
  audience            = ["api://AzureADTokenExchange"]
  issuer              = azurerm_kubernetes_cluster.this.oidc_issuer_url
  parent_id           = each.value
  subject             = "system:serviceaccount:${var.k8s_namespace}:${each.key}"
}

resource "azurerm_federated_identity_credential" "keda" {
  name                = "${lower(var.project_name)}-keda-fic"
  resource_group_name = local.resource_group_name
  audience            = ["api://AzureADTokenExchange"]
  issuer              = azurerm_kubernetes_cluster.this.oidc_issuer_url
  parent_id           = data.terraform_remote_state.identity.outputs.keda_identity_id
  subject             = "system:serviceaccount:kube-system:keda-operator"
}

resource "azurerm_role_assignment" "aks_appgw_contributor" {
  scope                            = data.terraform_remote_state.base.outputs.resource_group_id
  role_definition_name             = "Contributor"
  principal_id                     = azurerm_kubernetes_cluster.this.identity[0].principal_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "agic_vnet_contributor" {
  scope                            = data.terraform_remote_state.network.outputs.virtual_network_id
  role_definition_name             = "Network Contributor"
  principal_id                     = azurerm_kubernetes_cluster.this.ingress_application_gateway[0].ingress_application_gateway_identity[0].object_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  count = try(data.terraform_remote_state.acr.outputs.acr_id, null) != null ? 1 : 0

  scope                            = data.terraform_remote_state.acr.outputs.acr_id
  role_definition_name             = "AcrPull"
  principal_id                     = azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "aks_monitoring_publisher" {
  scope                            = data.terraform_remote_state.monitoring.outputs.log_analytics_workspace_id
  role_definition_name             = "Monitoring Metrics Publisher"
  principal_id                     = azurerm_kubernetes_cluster.this.oms_agent[0].oms_agent_identity[0].object_id
  skip_service_principal_aad_check = true
}

resource "azurerm_monitor_metric_alert" "node_cpu" {
  name                = "shoppulse-aks-node-cpu-high"
  resource_group_name = local.resource_group_name
  scopes              = [azurerm_kubernetes_cluster.this.id]
  description         = "Average AKS node CPU is above 80 percent."
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.ContainerService/managedClusters"
    metric_name      = "node_cpu_usage_percentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = data.terraform_remote_state.monitoring.outputs.action_group_id
  }

  tags = {
    project     = var.project_name
    environment = var.environment
  }
}
