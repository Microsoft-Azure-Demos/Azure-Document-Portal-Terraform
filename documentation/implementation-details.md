# Project 03 — Azure Storage and Data Protection

**Technologies:** Azure, Terraform, Linux, Python/Flask, Azure Blob Storage, Managed Identity, Private Endpoint, Azure Backup

**Level:** Intermediate

---

## 1. Project Overview

This project demonstrates how to deploy secure Azure storage infrastructure, host a document management application on a Linux VM, implement private connectivity to Azure Blob Storage, configure storage lifecycle management, and protect the virtual machine using Azure Backup.

The infrastructure is deployed using Terraform, providing repeatable and automated provisioning of Azure resources.

## 2. Business Case

A growing company is migrating applications and business documents to Azure. It needs a secure and reliable solution for storing documents, controlling access to storage, reducing long-term storage costs, and recovering workloads in case of infrastructure failure or accidental loss.

The solution addresses the following challenges:

- **Secure data storage:** Store business documents centrally in Azure Blob Storage.
- **Network security:** Restrict storage connectivity by using Private Endpoints instead of relying on public network access.
- **Identity and access management:** Authenticate applications using Managed Identity and Azure RBAC.
- **Cost optimization:** Automatically transition older blobs to lower-cost storage tiers.
- **Business continuity:** Back up virtual machines and demonstrate recovery through a restore test.

## 3. Architecture

The project consists of two main environments:

### A. Secure Cloud Storage

- Azure Storage Account and Blob Containers
- Document Portal hosted on an Azure Linux VM
- System-assigned Managed Identity
- Azure RBAC for Blob Storage access
- Private Endpoint
- Private DNS Zone
- Storage Lifecycle Management

### B. Backup and Disaster Recovery

- Recovery Services Vault
- Azure VM Backup
- Backup policy and retention
- Recovery points
- VM restore and validation

The Document Portal provides the application workload used to validate storage connectivity and permissions.

## 4. Project Deliverables

### Deliverable 1 — Deploy a Document Portal and Azure Blob Storage

Deploy an Ubuntu Linux VM hosting a Flask-based Document Portal application. The application allows users to upload, list, download, and delete documents stored in Azure Blob Storage.

**Azure resources and components:**

- Linux Virtual Machine
- Virtual Network and Subnet
- Storage Account
- Blob Containers
- System-assigned Managed Identity
- Azure RBAC role assignment

**Application functionality:**

- Upload documents to Blob Storage
- List stored documents
- Download documents
- Delete documents

The VM uses Managed Identity to authenticate against Azure Storage without storing storage account keys or credentials in the application.

### Deliverable 2 — Secure Storage Connectivity Using Private Endpoint

Demonstrate the difference between accessing Azure Blob Storage through its public endpoint and through a Private Endpoint.

The application and its identity configuration remain unchanged. Only the storage network configuration changes.

#### Test A — Without Private Endpoint

Deploy the infrastructure with:

```hcl
enable_private_endpoint = false
```

- Allow storage connectivity through the public endpoint.
- Test document upload, download, and deletion.
- Verify storage connectivity from the VM.

#### Test B — With Private Endpoint

Change the configuration to:

```hcl
enable_private_endpoint = true
```

- Deploy a Private Endpoint for Blob Storage.
- Configure Private DNS and link it to the Virtual Network.
- Verify that the Storage Account hostname resolves to a private IP from the VM.
- Disable public network access to the Storage Account.
- Repeat upload, download, and delete operations.

**Comparison**

| Feature | Without Private Endpoint | With Private Endpoint |
|---|---|---|
| Connection | Public endpoint | Private endpoint |
| DNS resolution | Public IP | Private IP within VNet |
| Public network access | Enabled | Disabled |
| Application authentication | Managed Identity | Managed Identity |
| RBAC | Required | Required |
| File operations | Tested | Tested |

This demonstrates how private connectivity reduces the storage account's exposure to public networks while preserving application functionality.

### Deliverable 3 — Storage Lifecycle Management

Configure Azure Storage Lifecycle Management to automatically move older documents into more cost-effective storage tiers.

**Lifecycle rules:**

| Rule | Condition | Action |
|---|---|---|
| Rule 1 | Blobs 30 days since last modification | Move eligible blobs to Cool |
| Rule 2 | Blobs 90 days since last modification | Move eligible Hot blobs to Cold |

The policy is managed through Terraform and applied to the Storage Account.

The goal is to demonstrate automated storage tier management and how organizations can balance storage cost, access frequency, and retrieval requirements.

> The configured age thresholds represent time since last modification, not sequential time spent in each tier. Actual tier transitions depend on rule eligibility and Azure's lifecycle processing.

### Deliverable 4 — Azure Backup and Disaster Recovery

Implement VM backup using Azure Backup and a Recovery Services Vault.

**Resources and configuration:**

- Recovery Services Vault
- VM Backup
- Backup policy
- Scheduled backups
- Retention configuration
- Recovery points

Configure a daily backup schedule with an appropriate retention period.

The Recovery Services Vault manages backup jobs, policies, and recovery points for the protected VM.

### Deliverable 5 — Restore and Recovery Validation

Perform a recovery test to verify that the backup can be used to recover the workload.

**Recovery procedure:**

1. Trigger or wait for a successful VM backup.
2. Verify that a recovery point is available.
3. Initiate a VM restore to a separate recovery environment.
4. Verify that the restored VM boots successfully.
5. Test the restored Document Portal.
6. Confirm that the application can reconnect to Blob Storage.

The restore test validates the recovery process rather than just the backup configuration.

---

## 5. Deployment

### Prerequisites

- Azure subscription
- Azure CLI
- Terraform
- SSH key
- Git

Authenticate with Azure:

```bash
az login
```

Verify the active subscription:

```bash
az account show
```

### Clone the repository

```bash
git clone <repository-url>
cd 03-azure-storage-backup
```

### Configure Terraform variables

Create your `terraform.tfvars` file and configure the required variables.

Example:

```hcl
location                  = "germanywestcentral"
enable_private_endpoint   = false
```

### Initialize Terraform

```bash
terraform init
```

### Review deployment

```bash
terraform plan
```

### Deploy infrastructure

```bash
terraform apply
```

### Test without Private Endpoint

Set:

```hcl
enable_private_endpoint = false
```

Deploy and verify the Document Portal can perform all Blob Storage operations.

### Test with Private Endpoint

Change the variable:

```hcl
enable_private_endpoint = true
```

Apply the configuration:

```bash
terraform apply
```

Verify private DNS resolution and repeat the application tests.

### Deploy lifecycle management and backup

Apply the lifecycle policy and backup infrastructure according to the Terraform configuration, then verify policy configuration, backup job status, and recovery points.

---

## 6. Results

The project demonstrates the following Azure capabilities:

- Automated infrastructure provisioning using Terraform.
- Deployment of a Linux VM hosting a Flask document management application.
- Integration of a web application with Azure Blob Storage.
- Authentication using Managed Identity.
- Storage access control using Azure RBAC.
- Comparison of public and private storage connectivity.
- Private Endpoint and Private DNS configuration.
- Automated storage lifecycle tiering.
- Azure VM Backup configuration.
- Recovery point verification and VM restore testing.

Screenshots documenting the deployment, configuration, and validation results are available in the `screenshots/` directory.

---

## 7. Repository Structure

```text
iac-terraform/
├── dev/
│   └── .terraform/
├── documentation/
├── modules/
│   ├── networking/
│   ├── private-endpoint/
│   ├── resource-group/
│   ├── storage-account/
│   ├── vm/
│   └── vm-backup/
├── others/
│   ├── diagrams/
│   ├── modules/
│   │   ├── networking/
│   │   ├── private-endpoint/
│   │   └── security/
│   └── screenshots/
└── remote-backend/

```

---

## 8. Security Considerations

- Use Managed Identity instead of hardcoded credentials.
- Apply least-privilege RBAC.
- Disable anonymous blob access.
- Enforce HTTPS and a minimum TLS version.
- Use Private Endpoints for private storage connectivity.
- Disable public network access when private connectivity is configured.
- Store Terraform state securely.
- Avoid committing secrets or sensitive configuration files.

---

## 9. Cost Management

Resources in this project may incur Azure charges, including:

- Virtual Machine compute and disks
- Storage Account capacity and transactions
- Private Endpoint
- Recovery Services Vault backup storage
- Networking resources

Use the lowest practical VM size for the demo, monitor storage and backup consumption, and remove resources when they are no longer required.

---

## 10. Skills Demonstrated

- Infrastructure as Code with Terraform
- Azure Virtual Machines
- Azure Blob Storage
- Storage Lifecycle Management
- Azure Virtual Network and Subnets
- Private Endpoint and Private DNS
- Managed Identity
- Azure RBAC
- Azure Backup
- Recovery Services Vault
- Disaster Recovery and Restore Testing
- Linux administration
- Python and Flask
- Cloud security and cost optimization

---

## 11. Cleanup

After completing the tests and preserving any required evidence, remove the demo resources to avoid ongoing costs.

```bash
terraform destroy
```

Review the resources and backup retention or soft-delete protections before cleanup, as some backup resources may require additional steps.

---

## Conclusion

This project combines secure storage, private networking, application integration, lifecycle management, and backup recovery into a practical Azure implementation.

It demonstrates not only how to provision Azure infrastructure using Terraform, but also how to secure data access, optimize storage costs, and validate workload recovery through an actual restore process.
