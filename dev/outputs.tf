// Displays the Resource Group that contains the complete solution.
output "resource_group_name" {
  description = "Name of the development Resource Group."
  value       = module.resource_group.resource_group_name
}

output "resource_group_id" {
  description = "Resource ID of the development Resource Group."
  value       = module.resource_group.resource_group_id
}

// Displays the network boundary hosting the VM and Storage Private Endpoint.
output "virtual_network_id" {
  description = "Resource ID of the solution VNet."
  value       = module.networking.virtual_network_id
}

// Displays the subnet ID where the portal VM is deployed.
output "app_subnet_id" {
  description = "Resource ID of the portal VM app subnet."
  value       = module.networking.app_subnet_id
}

// Displays the Storage Account and private Blob container information.
output "storage_account_name" {
  description = "Name of the portal's Storage Account."
  value       = module.storage.storage_account_name
}

output "storage_account_id" {
  description = "Resource ID of the portal's Storage Account."
  value       = module.storage.storage_account_id
}

output "storage_container_id" {
  description = "Resource ID of the private documents Blob container."
  value       = module.storage.storage_container_id
}

output "storage_private_endpoint_id" {
  description = "Resource ID of the Storage Account Blob private endpoint."
  value       = var.enable_private_endpoint ? module.private_endpoint.private_endpoint_id : null
}

// Displays the portal URL after the VM has been provisioned.
output "portal_url" {
  description = "HTTP URL for the document portal."
  value       = "http://${module.vm.public_ip_address}"
}

output "virtual_machine_id" {
  description = "Resource ID of the portal VM."
  value       = module.vm.virtual_machine_id
}

output "recovery_services_vault_id" {
  description = "Resource ID of the VM Recovery Services vault."
  value       = module.vm_backup.vault_id
}

output "vm_backup_policy_id" {
  description = "Resource ID of the portal VM backup policy."
  value       = module.vm_backup.backup_policy_id
}

output "vm_managed_identity_principal_id" {
  description = "Principal ID of the VM identity granted Blob data access."
  value       = module.vm.managed_identity_principal_id
}