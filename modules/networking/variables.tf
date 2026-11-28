variable "resource_group_name" {
  description = "Name of the Azure resource group that contains the networking resources."
  type        = string
  default     = "azure-documental-portal-dev-rg"
}

variable "selected_region" {
  description = "Azure region where the resource group and networking resources are deployed."
  type        = string
  default     = "germanywestcentral"
}

variable "virtual_network_name" {
  description = "Name of the Azure Virtual Network."
  type        = string
  default     = "azure-documental-portal-dev-vnet"
}

variable "virtual_network_address_space" {
  description = "Address spaces allocated to the Virtual Network."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "app_subnet_name" {
  description = "Name of the subnet that hosts the application VM."
  type        = string
  default     = "azure-documental-portal-dev-app-subnet"
}

variable "app_subnet_address_prefixes" {
  description = "IPv4 address prefixes allocated to the app subnet."
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

variable "private_endpoint_subnet_name" {
  description = "Name of the dedicated subnet that hosts storage private endpoint interfaces."
  type        = string
  default     = "azure-documental-portal-dev-private-endpoint-subnet"
}

variable "private_endpoint_subnet_address_prefixes" {
  description = "IPv4 address prefixes allocated to the private endpoint subnet."
  type        = list(string)
  default     = ["10.0.2.0/24"]
}

variable "network_security_group_name" {
  description = "Name of the Network Security Group associated with the app subnet."
  type        = string
  default     = "azure-documental-portal-dev-nsg"
}

variable "ssh_source_address_prefix" {
  description = "Source CIDR or Azure service tag allowed to SSH. Internet is for temporary testing only; restrict to a trusted CIDR afterward."
  type        = string
  default     = "Internet"
}

variable "tags" {
  description = "Tags applied to resources that support Azure resource tags."
  type        = map(string)
  default     = {}
}