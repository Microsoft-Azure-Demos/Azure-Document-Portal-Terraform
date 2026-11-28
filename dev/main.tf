


// Creates the shared Resource Group once so all other modules can use it
// without competing to manage the same Azure resource.
module "resource_group" {
  source = "../modules/resource-group"

  resource_group_name = var.resource_group_name
  selected_region     = var.selected_region
  tags                = var.tags
}

// Creates the VNet, app and private endpoint subnets, and app-subnet NSG
// inside the Resource Group created above.
module "networking" {
  source = "../modules/networking"

  resource_group_name       = module.resource_group.resource_group_name
  selected_region           = var.selected_region
  ssh_source_address_prefix = var.ssh_source_address_prefix
  tags                      = var.tags
}

// Creates private Blob Storage and links its Private Link DNS zone to the VNet.
// The portal uploads documents at runtime; Terraform does not upload documents.
module "storage" {
  source = "../modules/storage-account"

  resource_group_name           = module.resource_group.resource_group_name
  selected_region               = var.selected_region
  storage_account_name          = var.storage_account_name
  storage_container_name        = var.storage_container_name
  public_network_access_enabled = !var.enable_private_endpoint
  tags                          = var.tags
}

// Optional Private Endpoint demonstration. Set enable_private_endpoint=false
// in terraform.tfvars to deploy public Storage access instead.
module "private_endpoint" {
  source = "../modules/private-endpoint"

  enabled                    = var.enable_private_endpoint
  resource_group_name        = module.resource_group.resource_group_name
  selected_region            = var.selected_region
  storage_account_id         = module.storage.storage_account_id
  virtual_network_id         = module.networking.virtual_network_id
  private_endpoint_subnet_id = module.networking.private_endpoint_subnet_id
  tags                       = var.tags
}

// Deploys the portal VM into the app subnet. It receives Storage Account
// configuration and a Blob Data Contributor assignment for its managed identity.
// Waiting for storage creation also ensures the private endpoint and DNS zone
// association exist before the VM's first-boot script starts the application.
module "vm" {
  source = "../modules/vm"

  resource_group_name    = module.resource_group.resource_group_name
  selected_region        = var.selected_region
  app_subnet_id          = module.networking.app_subnet_id
  storage_account_id     = module.storage.storage_account_id
  storage_account_name   = module.storage.storage_account_name
  storage_container_name = var.storage_container_name
  admin_ssh_public_key   = var.admin_ssh_public_key
  virtual_machine_size   = var.virtual_machine_size
  tags                   = var.tags

  depends_on = [module.storage, module.private_endpoint]
}

// Protects the portal VM with daily Azure Backup. Recovery points are created
// by scheduled backup jobs after protection has been enabled.
module "vm_backup" {
  source = "../modules/vm-backup"

  resource_group_name = module.resource_group.resource_group_name
  selected_region     = var.selected_region
  virtual_machine_id  = module.vm.virtual_machine_id
  retention_days      = var.vm_backup_retention_days
  tags                = var.tags
}
