// Gives the portal VM a stable public IPv4 address for external HTTP access.
// Standard SKU public IPs are static and require explicit NSG rules, which are
// provided by the app subnet's NSG in the networking module.
resource "azurerm_public_ip" "this" {
  name                = var.public_ip_name
  location            = var.selected_region
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

// Creates the VM's network interface and places it in the app subnet.
// The public IP is bound to the NIC's primary IPv4 configuration for external
// portal traffic; the subnet-level NSG already filters that traffic.
resource "azurerm_network_interface" "this" {
  name                = var.network_interface_name
  location            = var.selected_region
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "primary"
    primary                       = true
    subnet_id                     = var.app_subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.this.id
  }
}

// Creates the Ubuntu Linux VM that hosts the Dockerized document portal.
// Password authentication is disabled in favor of the supplied SSH public key.
// Custom Data runs custom-data.sh on first boot to install Docker and launch
// the portal container; the Storage Account values are supplied from Terraform.
resource "azurerm_linux_virtual_machine" "this" {
  name                            = var.virtual_machine_name
  computer_name                   = var.computer_name
  location                        = var.selected_region
  resource_group_name             = var.resource_group_name
  size                            = var.virtual_machine_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.this.id]
  custom_data = base64encode(templatefile("${path.module}/custom-data.sh", {
    storage_account_name   = var.storage_account_name
    storage_container_name = var.storage_container_name
  }))
  tags = var.tags

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  identity {
    type = "SystemAssigned"
  }

  os_disk {
    name                 = "${var.virtual_machine_name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = var.os_disk_size_gb
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}

// Grants the VM's system-assigned managed identity permission to upload, list,
// download, and delete blobs throughout this Storage Account. The identity
// principal is obtained from the VM itself, so no account keys or app secrets
// are needed for Azure Storage authentication.
resource "azurerm_role_assignment" "storage_blob_contributor" {
  scope                            = var.storage_account_id
  role_definition_name             = "Storage Blob Data Contributor"
  principal_id                     = azurerm_linux_virtual_machine.this.identity[0].principal_id
  principal_type                   = "ServicePrincipal"
  skip_service_principal_aad_check = true
}