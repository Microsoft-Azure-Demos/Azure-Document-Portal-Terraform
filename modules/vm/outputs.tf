// Public IPv4 address users can use to reach the portal over HTTP.
output "public_ip_address" {
  description = "Static public IPv4 address assigned to the portal VM."
  value       = azurerm_public_ip.this.ip_address
}

// Exposes the VM ID for downstream management and monitoring integrations.
output "virtual_machine_id" {
  description = "Resource ID of the portal Linux VM."
  value       = azurerm_linux_virtual_machine.this.id
}

// Exposes the VM's system-assigned identity principal for auditing or other
// access assignments without exposing any credentials.
output "managed_identity_principal_id" {
  description = "Principal ID of the VM's system-assigned managed identity."
  value       = azurerm_linux_virtual_machine.this.identity[0].principal_id
}

// Exposes the VM's network interface ID for diagnostics and network controls.
output "network_interface_id" {
  description = "Resource ID of the VM network interface."
  value       = azurerm_network_interface.this.id
}