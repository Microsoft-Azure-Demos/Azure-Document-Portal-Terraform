// Exposes the Storage Account ID for downstream resource dependencies.
output "storage_account_id" {
  value       = azurerm_storage_account.this.id
  description = "The ID of the Storage Account."
}

// Exposes the Blob container ID for downstream upload or access configuration.
output "storage_container_id" {
  value       = azurerm_storage_container.this.id
  description = "The ID of the Blob container."
}

// Exposes the Storage Account name for application configuration.
output "storage_account_name" {
  value       = azurerm_storage_account.this.name
  description = "The name of the Storage Account."
}

// Exposes the primary Blob endpoint address.
output "storage_account_primary_endpoint" {
  value       = azurerm_storage_account.this.primary_blob_endpoint
  description = "Primary Blob endpoint for the Storage Account."
}
