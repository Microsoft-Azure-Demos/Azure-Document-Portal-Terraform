variable "resource_group_name" {
  description = "Resource group containing the Recovery Services vault and VM."
  type        = string
}

variable "selected_region" {
  description = "Azure region for the Recovery Services vault."
  type        = string
}

variable "virtual_machine_id" {
  description = "Resource ID of the VM to protect."
  type        = string
}

variable "retention_days" {
  description = "Number of days to retain daily VM recovery points."
  type        = number
  default     = 7

  validation {
    condition     = var.retention_days >= 7 && floor(var.retention_days) == var.retention_days
    error_message = "Daily Azure VM backup retention must be a whole number of at least 7 days."
  }
}

variable "vault_name" {
  description = "Name of the Recovery Services vault."
  type        = string
  default     = "azure-documental-portal-dev-rsv"
}

variable "tags" {
  description = "Tags applied to the Recovery Services vault."
  type        = map(string)
  default     = {}
}
