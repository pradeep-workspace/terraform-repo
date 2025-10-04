terraform {
  backend "azurerm" {
    resource_group_name   = "rg-module"
    storage_account_name  = "storagemoduleaccount"
    container_name        = "tfstate"
    key                   = "terraform.tfstate"
  }
}
