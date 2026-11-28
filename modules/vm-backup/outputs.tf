output "vault_id" {
  description = "Resource ID of the Recovery Services vault."
  value       = azurerm_recovery_services_vault.this.id
}

output "vault_name" {
  description = "Name of the Recovery Services vault."
  value       = azurerm_recovery_services_vault.this.name
}

output "backup_policy_id" {
  description = "Resource ID of the VM backup policy."
  value       = azurerm_backup_policy_vm.this.id
}

output "protected_vm_id" {
  description = "Resource ID of the VM backup protection item."
  value       = azurerm_backup_protected_vm.this.id
}
