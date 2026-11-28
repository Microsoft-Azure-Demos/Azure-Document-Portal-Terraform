variable "resource_group_name" {
  description = "Name of the existing resource group that contains the storage and private endpoint resources."
  type        = string
  default     = "azure-documental-portal-dev-rg"
}

variable "selected_region" {
  description = "Azure region for the Storage Account and Blob private endpoint."
  type        = string
  default     = "germanywestcentral"
}

variable "storage_container_name" {
  description = "Name of the Blob container that stores portal documents."
  type        = string
  default     = "documents"
}

variable "storage_account_name" {
  description = "Globally unique lowercase alphanumeric Azure Storage Account name (3-24 characters)."
  type        = string
  default     = "azdocumentalportaldev"
}

variable "public_network_access_enabled" {
  description = "Whether public network access to the Storage Account is enabled."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to Azure resources that support resource tags."
  type        = map(string)
  default     = {}
}