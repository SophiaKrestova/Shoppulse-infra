data "terraform_remote_state" "base" {
  backend = "local"

  config = {
    path = "${path.module}/../base/terraform.tfstate"
  }
}

data "azurerm_client_config" "current" {}

data "terraform_remote_state" "monitoring" {
  backend = "local"

  config = {
    path = "${path.module}/../monitoring/terraform.tfstate"
  }
}
