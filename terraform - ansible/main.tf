terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.100.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# ------------------------
# Variables (override via terraform.tfvars if you like)
# ------------------------
variable "location" {
  type    = string
  default = "Canada Central"
}
variable "ansible_playbook" {
description = "Path to the Ansible playbook"
type        = string
# default     = "C:\\Users\\Pradeep\\.ssh\\install-nginx.yml"
}


variable "resource_group_name" {
  type    = string
  default = "rg-ansible-nginx"
}

variable "vnet_name" {
  type    = string
  default = "vnet-nginx"
}

variable "subnet_name" {
  type    = string
  default = "snet-nginx"
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

# Your existing keys on your Ubuntu machine
variable "ssh_public_key_path" {
  type    = string
  default = "C:\\Users\\Pradeep\\.ssh\\ansiblekey.pub"   # change if needed
}

variable "ssh_private_key_path" {
  type    = string
  default = "C:\\Users\\Pradeep\\.ssh\\ansiblekey.pem"   # change if needed
}

# ------------------------
# RG + Networking
# ------------------------
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  address_space       = ["10.30.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "subnet" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.30.1.0/24"]
}

resource "azurerm_network_security_group" "nsg" {
  name                = "nsg-nginx"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "Allow-SSH"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-HTTP"
    priority                   = 1010
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_public_ip" "pip" {
  name                = "pip-nginx"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "nic" {
  name                = "nic-nginx"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "ipcfg"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }
}

resource "azurerm_network_interface_security_group_association" "nsg_assoc" {
  network_interface_id      = azurerm_network_interface.nic.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

# ------------------------
# Ubuntu VM
# ------------------------
resource "azurerm_linux_virtual_machine" "vm" {
  name                = "vm-ansible-nginx"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = "Standard_B1s"
  admin_username      = var.admin_username
  network_interface_ids = [azurerm_network_interface.nic.id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = file(var.ssh_public_key_path)
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    name                 = "osdisk-ansible-nginx"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  disable_password_authentication = true
  provision_vm_agent              = true
}

# ------------------------
# Run Ansible from your Ubuntu host to install Nginx
# ------------------------
resource "null_resource" "ansible_install_nginx" {
  triggers = {
    vm_id = azurerm_linux_virtual_machine.vm.id
    ip    = azurerm_public_ip.pip.ip_address
  }

  provisioner "local-exec" {
    command = <<-BASH
      set -euo pipefail

      # Write inventory.ini with hardcoded values from Terraform
      cat > inventory.ini <<EOF
[nginx_hosts]
${azurerm_public_ip.pip.ip_address} ansible_user=${var.admin_username} ansible_ssh_private_key_file=${var.ssh_private_key_path}
EOF

      # Write ansible.cfg
      cat > ansible.cfg <<EOF
[defaults]
inventory = ./inventory.ini
host_key_checking = False
timeout = 30
retry_files_enabled = False
EOF

      # Fix key permissions
      chmod 600 ${var.ssh_private_key_path}

      # Run Ansible playbook
      # ansible-playbook -i inventory.ini install-nginx.yml
      ansible-playbook -i inventory.ini ${var.ansible_playbook}
    BASH

    interpreter = ["/usr/bin/env", "bash", "-c"]
  }

  depends_on = [
    azurerm_linux_virtual_machine.vm,
    azurerm_network_interface_security_group_association.nsg_assoc
  ]
}


# output "vm_public_ip" {
#   value = azurerm_public_ip.pip.ip_address
# }

# output "nginx_url" {
#   value = "http://${azurerm_public_ip.pip.ip_address}"
# }