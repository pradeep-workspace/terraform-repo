variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "example-rg"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus"
}

variable "vnet_name" {
  description = "Virtual network name"
  type        = string
  default     = "example-vnet"
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_name" {
  description = "Subnet name"
  type        = string
  default     = "example-subnet"
}

variable "subnet_address_prefix" {
  description = "Address prefix for the subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "nic_name" {
  description = "Network interface name"
  type        = string
  default     = "example-nic"
}

variable "vm_name" {
  description = "Virtual machine name"
  type        = string
  default     = "example-vm"
}

variable "vm_size" {
  description = "Size of the virtual machine"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Admin username for the VM"
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Admin password for the VM"
  type        = string
  sensitive   = true
  default     = "P@ssw0rd1234!"
}

variable "vm_count" {
  description = "Number of virtual machines to deploy"
  type        = number
  default     = 3
}

variable "vm_config" {
  description = "List of VM configurations"
  type = list(object({
    name     = string
    size     = string
    username = string
    password = string
  }))
  default = [
    {
      name     = "example-vm-1"
      size     = "Standard_B1s"
      username = "user1"
      password = "P@ssw0rd1!"
    },
    {
      name     = "example-vm-2"
      size     = "Standard_B2s"
      username = "user2"
      password = "P@ssw0rd2!"
    },
    {
      name     = "example-vm-3"
      size     = "Standard_B1ms"
      username = "user3"
      password = "P@ssw0rd3!"
    }
  ]
}