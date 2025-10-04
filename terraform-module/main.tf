provider "azurerm" {
  features {}
}

module "resource_group" {
  source   = "./modules/resource_group"
  name     = var.resource_group_name
  location = var.location
}

module "network" {
  source              = "./modules/network"
  vnet_name           = var.vnet_name
  vnet_address_space  = var.vnet_address_space
  subnet_name         = var.subnet_name
  subnet_address_prefix = var.subnet_address_prefix
  nic_name            = var.nic_name
  public_ip_name      = "${var.vm_name}-public-ip"
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
}

# module "virtual_machine" {
#   source              = "./modules/virtual_machine"
#   vm_name             = var.vm_name
#   resource_group_name = module.resource_group.name
#   location            = module.resource_group.location
#   vm_size             = var.vm_size
#   admin_username      = var.admin_username
#   admin_password      = var.admin_password
#   network_interface_id = module.network.nic_id
# }

# module "virtual_machine" {
#   source              = "./modules/virtual_machine"
#   count               = var.vm_count
#   vm_name             = "${var.vm_name}-${count.index + 1}"
#   resource_group_name = module.resource_group.name
#   location            = module.resource_group.location
#   vm_size             = var.vm_size
#   admin_username      = var.admin_username
#   admin_password      = var.admin_password
#   network_interface_id = module.network.nic_id
# }

module "virtual_machine" {
  source               = "./modules/virtual_machine"
  count                = length(var.vm_config)
  vm_name              = var.vm_config[count.index].name
  resource_group_name  = module.resource_group.name
  location             = module.resource_group.location
  vm_size              = var.vm_config[count.index].size
  admin_username       = var.vm_config[count.index].username
  admin_password       = var.vm_config[count.index].password
  network_interface_id = module.network.nic_id
}