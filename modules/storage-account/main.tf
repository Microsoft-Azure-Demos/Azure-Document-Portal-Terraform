// Creates the StorageV2 account that stores the portal's uploaded documents.
// Standard/LRS provides locally redundant storage in the selected Azure region.
resource "azurerm_storage_account" "this" {
  name                            = var.storage_account_name
  resource_group_name             = var.resource_group_name
  location                        = var.selected_region
  account_kind                    = "StorageV2"
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  access_tier                     = "Hot"
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = var.public_network_access_enabled
  tags                            = var.tags
}

// Creates the private Blob container that holds documents uploaded by the
// portal. Anonymous access is disabled so the VM's managed identity controls
// document data operations.
resource "azurerm_storage_container" "this" {
  name                  = var.storage_container_name
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = "private"
}

// Moves block blobs in the documents container from Hot to Cool after 30 days,
// then to Cold after 90 days since their last modification.
resource "azurerm_storage_management_policy" "this" {
  storage_account_id = azurerm_storage_account.this.id

  rule {
    name    = "documents-tiering"
    enabled = true

    filters {
      prefix_match = ["${var.storage_container_name}/"]
      blob_types   = ["blockBlob"]
    }

    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 30
        tier_to_cold_after_days_since_modification_greater_than = 90
      }
    }
  }
}
