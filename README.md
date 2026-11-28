# Azure Document Portal — Terraform

This Terraform configuration deploys the Azure infrastructure for the Document
Portal in the `dev` environment. It creates a Linux VM running the containerized
portal, a private Blob Storage container for uploaded documents, networking,
optional Storage Private Link, Blob lifecycle management, and VM backup.

## Architecture

- **Resource group:** shared by the development resources.
- **Networking:** virtual network, app subnet, optional private endpoint subnet,
  and an NSG for the app subnet.
- **Storage:** Standard LRS StorageV2 account and private `documents` container.
  The VM's system-assigned identity receives Blob Data Contributor access.
- **Blob lifecycle:** block blobs in `documents/` start Hot, move to Cool after
  30 days, and Cold after 90 days since last modification.
- **Private Link:** optional Blob private endpoint and private DNS resources.
- **Portal VM:** Ubuntu 22.04 VM with Docker and the portal image started by
  cloud-init.
- **VM backup:** Standard Recovery Services vault with locally redundant
  storage, daily backup at 23:00 UTC, and configurable daily retention.

Terraform does not upload documents or create a recovery point directly.
Recovery points are produced by Azure Backup after VM protection is enabled and
a scheduled backup completes. Restoring to a new VM is an on-demand operation
from an available recovery point.

## Prerequisites

- Terraform 1.9 or later (the development root itself requires 1.5 or later;
  the backend bootstrap requires 1.9 or later).
- Azure CLI, signed in to the intended subscription.
- Azure permissions to create resources and role assignments. The deployment
  assigns Storage Blob Data Contributor to the VM identity.
- An SSH public key for the VM administrator. Supply the `.pub` key contents;
  never put a private key in Terraform variables.

```powershell
az login
az account set --subscription "<subscription-id>"
```

## Configure the development environment

Review [`dev/terraform.tfvars`](./dev/terraform.tfvars) before deploying:

- Set `storage_account_name` to a globally unique, lowercase name (3–24
  characters).
- Set `admin_ssh_public_key` to your own SSH public key.
- Change `ssh_source_address_prefix` from `Internet` to your trusted public IP
  in CIDR form, such as `203.0.113.10/32`.
- Set `enable_private_endpoint` to `true` for private Blob access, or `false`
  for the public-access comparison.
- Set `vm_backup_retention_days` to the required whole number of days. The
  current Azure daily-backup policy requires at least 7 days.
- Adjust the region, VM size, and resource group name if needed.

When `enable_private_endpoint = true`, Terraform creates the endpoint and
private DNS resources and disables public Storage network access. When it is
`false`, those endpoint resources are omitted and public Storage network access
is enabled.

## Azure Storage backend for Terraform state

The `dev` root declares an Azure Storage backend. Bootstrap its storage
resources first using the separate `remote-backend` configuration. Review
[`remote-backend/terraform.tfvars`](./remote-backend/terraform.tfvars), making
the storage account name globally unique if necessary.

```powershell
Set-Location .\remote-backend
terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

After it finishes, use the backend resource group, account, and container names
from that configuration's outputs to initialize the `dev` backend. Provide a
unique state key for this environment:

```powershell
Set-Location ..\dev
terraform init `
  -backend-config="resource_group_name=<backend-resource-group>" `
  -backend-config="storage_account_name=<backend-storage-account>" `
  -backend-config="container_name=<backend-container>" `
  -backend-config="key=azure-document-portal-dev.tfstate" `
  -backend-config="use_azuread_auth=true"
```

The signed-in Azure identity needs Storage Blob Data Contributor access to the
state container. The bootstrap configuration assigns this role at its resource
group, which may take a short time to propagate.

For a local-only validation without configuring the remote backend, use
`terraform init -backend=false` from `dev`. Do not use that mode for a shared or
persistent deployment: Terraform state will be local.

## Plan and deploy

From `iac-terraform\dev`:

```powershell
terraform validate
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

Review the plan before applying. Terraform will create billable Azure
resources, including the VM, storage, and backup protection.

Useful outputs:

```powershell
terraform output -raw portal_url
terraform output -raw storage_account_name
terraform output -raw recovery_services_vault_id
terraform output -raw vm_backup_policy_id
```

## Backup and restore

Terraform creates the Recovery Services vault, daily policy, and VM protection
configuration. Azure Backup creates recovery points as backup jobs run; the
first point is available only after a backup completes.

To validate a restore, open the Recovery Services vault in the Azure portal,
select **Backup items** → **Azure Virtual Machine**, choose the protected VM,
then select a recovery point and **Restore VM**. Choose restore to a new VM for
validation and remove that test VM when finished. Restores can create additional
compute, disk, and networking costs.

## Cleanup

Before removing the deployment, stop VM backup protection and remove retained
backup data as appropriate. Azure Backup soft delete can delay vault removal
and may retain billable data. Then review and run `terraform destroy` from
`dev`; destroy the separate backend only after the development state is no
longer needed.

## Further reading and screenshots

- [Implementation details](./documentation/implementation-details.md) — project
  architecture, components, and deployment details.
- [Backup and disaster recovery](./documentation/backup-and-disaster-recovery.md)
  — explains Azure Backup, recovery points, restore, and DR.
- [Deployment screenshots](./documentation/screenshots/) — visual evidence of
  the portal, storage lifecycle configuration, Private Endpoint comparison,
  and VM backup.