variable "enabled" {
  description = "Whether to create the private endpoint and its private DNS resources."
  type        = bool
  default     = true
}

variable "resource_group_name" {
  description = "Name of the resource group containing the private endpoint resources."
  type        = string
}

variable "selected_region" {
  description = "Azure region for the private endpoint."
  type        = string
}

variable "storage_account_id" {
  description = "Resource ID of the Storage Account targeted by the private endpoint."
  type        = string
}

variable "virtual_network_id" {
  description = "Resource ID of the VNet linked to the Blob Private DNS zone."
  type        = string
}

variable "private_endpoint_subnet_id" {
  description = "Resource ID of the subnet that hosts the private endpoint."
  type        = string
}

variable "private_endpoint_name" {
  description = "Name of the Blob Storage private endpoint."
  type        = string
  default     = "azure-documental-portal-dev-storage-blob-pe"
}

variable "private_dns_zone_name" {
  description = "Name of the private DNS zone for Azure Blob Storage."
  type        = string
  default     = "privatelink.blob.core.windows.net"
}

variable "private_dns_zone_virtual_network_link_name" {
  description = "Name of the Private DNS zone link to the project VNet."
  type        = string
  default     = "azure-documental-portal-dev-blob-dns-link"
}

variable "tags" {
  description = "Tags applied to private endpoint resources."
  type        = map(string)
  default     = {}
}