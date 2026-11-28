
// Creates the single Resource Group used as the lifecycle boundary for the
// development environment's networking, Storage Account, and portal VM.
resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.selected_region
  tags     = var.tags
}