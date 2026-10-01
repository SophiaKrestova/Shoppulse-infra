terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.12"
    }
  }
}

# Kept as a real file, not the shared providers symlink.
# "all" registers Microsoft.OperationalInsights and Microsoft.Insights
# the first time this stack is applied. The other stacks stay on "none".
provider "azurerm" {
  subscription_id                 = var.subscription_id
  resource_provider_registrations = "all"

  features {}
}
