data "terraform_remote_state" "base" {
  backend = "local"

  config = {
    path = "${path.module}/../base/terraform.tfstate"
  }
}

data "terraform_remote_state" "aks" {
  backend = "local"

  config = {
    path = "${path.module}/../aks/terraform.tfstate"
  }
}
