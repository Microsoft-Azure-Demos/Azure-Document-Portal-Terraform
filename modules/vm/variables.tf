variable "resource_group_name" {
  description = "Name of the existing resource group that contains the VM resources."
  type        = string
  default     = "azure-documental-portal-dev-rg"
}

variable "selected_region" {
  description = "Azure region for the VM, public IP, and network interface."
  type        = string
  default     = "germanywestcentral"
}

variable "virtual_machine_name" {
  description = "Name of the Azure Linux virtual machine."
  type        = string
  default     = "azure-documental-portal-dev-vm"
}

variable "computer_name" {
  description = "Hostname assigned to Ubuntu; keep it within Azure's 64-character Linux hostname limit."
  type        = string
  default     = "docportal-dev-vm"
}

variable "virtual_machine_size" {
  description = "Azure VM SKU used to run Docker and the document portal."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Non-root Linux administrator account used for SSH-key authentication."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "OpenSSH public key installed for the VM administrator; password login is disabled."
  type        = string
}

variable "os_disk_size_gb" {
  description = "Size of the VM's OS disk in GiB."
  type        = number
  default     = 30
}

variable "public_ip_name" {
  description = "Name of the static Standard public IP used for external portal access."
  type        = string
  default     = "azure-documental-portal-dev-pip"
}

variable "network_interface_name" {
  description = "Name of the NIC that connects the VM to the app subnet."
  type        = string
  default     = "azure-documental-portal-dev-nic"
}

variable "app_subnet_id" {
  description = "Resource ID of the app subnet that hosts the portal VM."
  type        = string
}

variable "storage_account_id" {
  description = "Resource ID of the Storage Account that the VM identity may access."
  type        = string
}

variable "storage_account_name" {
  description = "Storage Account name passed to the portal container as configuration."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "The Storage Account name must contain 3 to 24 lowercase letters or digits."
  }
}

variable "storage_container_name" {
  description = "Blob container name passed to the portal container as configuration."
  type        = string
  default     = "documents"

  validation {
    condition     = length(var.storage_container_name) >= 3 && length(var.storage_container_name) <= 63 && can(regex("^[a-z0-9]+(-[a-z0-9]+)*$", var.storage_container_name))
    error_message = "The Blob container name must be 3 to 63 lowercase letters, digits, or single hyphens, and cannot start or end with a hyphen."
  }
}

variable "tags" {
  description = "Tags applied to Azure resources that support resource tags."
  type        = map(string)
  default     = {}
}