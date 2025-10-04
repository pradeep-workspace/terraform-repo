output "nic_id" {
  value = azurerm_network_interface.this.id
}
output "private_ip_address" {
  value = azurerm_network_interface.this.private_ip_address
}
output "public_ip_address" {
  value = azurerm_public_ip.this.ip_address
}