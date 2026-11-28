output "private_endpoint_id" {
  description = "Resource ID of the Blob private endpoint, or null when disabled."
  value       = var.enabled ? azurerm_private_endpoint.blob[0].id : null
}

output "private_dns_zone_id" {
  description = "Resource ID of the Blob private DNS zone, or null when disabled."
  value       = var.enabled ? azurerm_private_dns_zone.blob[0].id : null
}