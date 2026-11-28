variable "resource_group_name" {
  description = "Name of the project Resource Group created by the networking module."
  type        = string
  default     = "azure-documental-portal-dev-rg"
}

variable "selected_region" {
  description = "Azure region for the development environment resources."
  type        = string
  default     = "germanywestcentral"
}

variable "storage_account_name" {
  description = "Globally unique lowercase alphanumeric Azure Storage Account name."
  type        = string
  default     = "azdocumentalportaldev"

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "The Storage Account name must contain 3 to 24 lowercase letters or digits."
  }
}

variable "storage_container_name" {
  description = "Name of the private Blob container used for portal documents."
  type        = string
  default     = "documents"

  validation {
    condition     = length(var.storage_container_name) >= 3 && length(var.storage_container_name) <= 63 && can(regex("^[a-z0-9]+(-[a-z0-9]+)*$", var.storage_container_name))
    error_message = "The Blob container name must be 3 to 63 lowercase letters, digits, or single hyphens, and cannot start or end with a hyphen."
  }
}

variable "enable_private_endpoint" {
  description = "Create the Blob Private Endpoint and enable private-only Storage access."
  type        = bool
  default     = true
}

variable "admin_ssh_public_key" {
  description = "OpenSSH public key for the VM administrator; password authentication is disabled."
  type        = string
}

variable "virtual_machine_size" {
  description = "Azure VM SKU used to run Docker and the document portal."
  type        = string
  default     = "Standard_B2s"
}

variable "vm_backup_retention_days" {
  description = "Number of days to retain daily VM backup recovery points."
  type        = number
  default     = 7

  validation {
    condition     = var.vm_backup_retention_days >= 7 && floor(var.vm_backup_retention_days) == var.vm_backup_retention_days
    error_message = "Daily VM backup retention must be a whole number of at least 7 days."
  }
}

variable "ssh_source_address_prefix" {
  description = "CIDR or service tag allowed to reach SSH. Internet is temporary test access; replace with a trusted CIDR."
  type        = string
  default     = "Internet"
}

variable "tags" {
  description = "Tags applied to Azure resources that support resource tags."
  type        = map(string)
  default = {
    project     = "azure-documental-portal"
    environment = "dev"
  }
}