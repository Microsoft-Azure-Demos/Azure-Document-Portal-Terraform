variable "selected_region" {
  description = "selected region"
  default     = "germanywestcentral"
  type        = string
}

variable "resource_group_name" {
  description = "resource group name"
  default     = "azure-document-portal-rg"
  type        = string

}

variable "storage_account_name" {
  description = "storage account name"
  default     = "egamordocumentportal"
  type        = string

}

variable "storage_container_name" {
  description = "storage container name"
  default     = "tfstate-container"
  type        = string

}
