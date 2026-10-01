terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.12"
    }
  }
}

# Real file, not the shared providers symlink, so this stack can register
# Microsoft.Compute the first time it is applied.
provider "azurerm" {
  subscription_id                 = var.subscription_id
  resource_provider_registrations = "all"

  features {}
}
