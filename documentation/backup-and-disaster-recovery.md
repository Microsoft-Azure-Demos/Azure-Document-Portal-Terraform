## Additional Information — Azure Backup, Restore & Disaster Recovery

Backup, Restore Points, and Disaster Recovery (DR) are related concepts in Azure, but they serve different purposes. Together, they form a data protection and business continuity strategy.

### 1. Backup

Backup is the process of creating and maintaining copies of data or workloads to protect against accidental deletion, corruption, system failures, or other data loss.

For the Document Portal VM, backup protects components such as:

- Operating system and VM disks
- Application files and configuration
- Docker configuration and installed components

Azure Backup provides scheduled protection and recovery capabilities for the VM.

### 2. Recovery Points

A recovery point represents a recoverable state of a protected workload at a particular point in time.

Recovery points allow a VM or its data to be restored to an earlier state after a failure or unwanted change.

**Mental model:** Backup is the protection process; recovery points are the saved states used for recovery.

### 3. Disaster Recovery (DR)

Disaster Recovery is the strategy and process of restoring business services after a major disruption, such as a regional outage or infrastructure failure.

A DR strategy may include:

- A secondary Azure region
- Replicated data
- Standby or redeployable infrastructure
- Failover and failback procedures
- Recovery plans and validation

Backup is one component of Disaster Recovery, but backup alone does not guarantee business continuity.

### 4. Backup vs. Disaster Recovery

| | Backup | Disaster Recovery |
|---|---|---|
| Purpose | Protect data and systems | Restore business service availability |
| Typical scenario | Deleted files, corrupted VM | Regional outage, major infrastructure failure |
| Recovery method | Restore from recovery point | Failover to alternate infrastructure |
| Infrastructure | Backup data and recovery capability | Secondary environment, replication, recovery procedures |
| Goal | Recover data or workload | Resume business operations |

### 5. Azure Protection Services

| Azure service | Purpose |
|---|---|
| Recovery Services Vault | Manages VM backup, policies, recovery points, and restore operations |
| Azure Backup | Protects supported workloads through backup and recovery |
| Backup Vault | Protects other supported workloads, such as Azure Disk Backup |
| Azure Site Recovery | Replicates workloads and supports failover and recovery to another location |

### 6. RPO and RTO

Two important Disaster Recovery metrics are Recovery Point Objective (RPO) and Recovery Time Objective (RTO).

- **RPO (Recovery Point Objective):** The maximum acceptable amount of data loss, measured in time.
- **RTO (Recovery Time Objective):** The maximum acceptable time to restore a service after a disruption.

Example:

| Metric | Target | Meaning |
|---|---|---|
| RPO | 1 hour | Acceptable data loss is limited to approximately one hour |
| RTO | 4 hours | The service should be restored within four hours |

### 7. Applying Backup and Recovery to the Document Portal

The project contains two separate components that require different protection strategies.

**Azure VM**
- Hosts Docker and the Flask Document Portal.
- Protected using Azure VM Backup.
- Recovery points managed through the Recovery Services Vault.
- Can be restored after VM deletion, corruption, or failure.

**Azure Blob Storage**
- Stores uploaded documents independently of the VM.
- Lifecycle Management optimizes storage costs by transitioning blobs between tiers.
- Requires a separate data protection strategy, such as blob versioning, soft delete, backup, or replication, depending on requirements.

> **Important:** Azure VM Backup protects the VM's disks. It does not automatically protect the documents stored separately in Azure Blob Storage.

### 8. Backup and Restore Demonstration

The project validates VM protection through the following workflow:

1. Create a Recovery Services Vault.
2. Configure a VM backup policy with schedule and retention.
3. Enable backup for the Document Portal VM.
4. Trigger an initial backup.
5. Verify the backup job completes successfully.
6. Confirm a recovery point is available.
7. Restore the VM from the recovery point, preferably to a separate environment.
8. Verify the restored VM boots, Docker is running, and the Document Portal is accessible.

This validates the recovery process rather than just the backup configuration.

### 9. Key Takeaways

- **Lifecycle Management:** Optimizes storage costs based on data access patterns.
- **Backup & Restore:** Recovers data or workloads from accidental deletion, corruption, or failure.
- **Disaster Recovery:** Restores business services after major disruptions, potentially using another region or environment.

These capabilities address different operational requirements and together contribute to a more resilient Azure architecture.
