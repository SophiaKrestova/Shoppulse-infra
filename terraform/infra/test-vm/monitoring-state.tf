data "terraform_remote_state" "monitoring" {
  backend = "local"

  config = {
    path = "${path.module}/../monitoring/terraform.tfstate"
  }
}
