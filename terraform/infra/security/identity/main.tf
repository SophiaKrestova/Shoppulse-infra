locals {
  resource_group_name = data.terraform_remote_state.base.outputs.resource_group_name
  location            = data.terraform_remote_state.base.outputs.resource_group_location
}

module "workload_identity" {
  source  = "Azure/avm-res-managedidentity-userassignedidentity/azurerm"
  version = "0.5.0"

  name                = "${lower(var.project_name)}-workload"
  location            = local.location
  resource_group_name = local.resource_group_name

  tags = {
    project     = var.project_name
    environment = var.environment
    purpose     = "workload-identity"
  }
}

# GitHub Actions in this repo — AcrPush only, not Key Vault.
module "gha_identity" {
  source  = "Azure/avm-res-managedidentity-userassignedidentity/azurerm"
  version = "0.5.0"

  name                = "${lower(var.project_name)}-gha"
  location            = local.location
  resource_group_name = local.resource_group_name

  tags = {
    project     = var.project_name
    environment = var.environment
    purpose     = "github-actions"
  }
}

resource "azurerm_federated_identity_credential" "github_actions" {
  name                = "github-shoppulse-infra-main"
  resource_group_name = local.resource_group_name
  audience            = ["api://AzureADTokenExchange"]
  issuer              = "https://token.actions.githubusercontent.com"
  parent_id           = module.gha_identity.resource_id
  subject             = "repo:SophiaKrestova/Shoppulse-infra:ref:refs/heads/main"
}
