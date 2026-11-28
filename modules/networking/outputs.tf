output "resource_group_name" {
  description = "Name of the resource group containing the networking resources."
  value       = var.resource_group_name
}

output "virtual_network_id" {
  description = "Resource ID of the project Virtual Network."
  value       = azurerm_virtual_network.this.id
}

output "virtual_network_name" {
  description = "Name of the project Virtual Network."
  value       = azurerm_virtual_network.this.name
}

output "app_subnet_id" {
  description = "Resource ID of the app subnet used by the VM."
  value       = azurerm_subnet.app.id
}

output "private_endpoint_subnet_id" {
  description = "Resource ID of the dedicated private endpoint subnet."
  value       = azurerm_subnet.private_endpoint.id
}

output "network_security_group_id" {
  description = "Resource ID of the NSG associated with the app subnet."
  value       = azurerm_network_security_group.this.id
}