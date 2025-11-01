# FreeIPA + Slurm HPC Cluster with Ansible

![alt text](image-3.png)

## 🎯 What This Project Does

This project automates the deployment of a **production-ready HPC cluster** with integrated identity management and workload scheduling, consisting of:

- **1 Management Node** (`mgmt`) - FreeIPA server with Slurm controller
- **2 Compute Nodes** (`compute1`, `compute2`) - FreeIPA clients with Slurm execution hosts
- **Centralized Identity Management** - FreeIPA with Kerberos authentication
- **Workload Management** - Slurm for job scheduling and resource management
- **Parallel Computing** - Multi-node job execution and load balancing
- **Database Accounting** - MariaDB for job tracking and resource usage

### Key Features

✅ **Complete HPC Stack** - Identity management + workload scheduling  
✅ **Production Architecture** - Following HPC best practices  
✅ **Automated Deployment** - Infrastructure as Code with Ansible  
✅ **Parallel Job Execution** - Real multi-node computing capability  
✅ **Access Control** - Role-based user management for HPC resources  
✅ **Job Accounting** - Complete audit trail and resource tracking  
✅ **Scalable Design** - Easy to add more compute nodes  
✅ **Enterprise Security** - Kerberos + TLS encryption throughout  

## 🏗️ Project Structure

```
FreeIPA/
├── Vagrantfile                     # VM definitions and provisioning
├── ansible.cfg                     # Ansible configuration
├── site.yml                        # Main playbook orchestrating all roles
├── requirements.yml                 # Ansible collection dependencies
├── test_freipa.sh                  # FreeIPA authentication test script
├── test_slurm.sh                   # Slurm parallel computing test script
├── simple_parallel_test.sh         # Quick parallel job verification
├── fix_slurm_nodes.sh              # Slurm troubleshooting script
├── README.md                       # This comprehensive documentation
│
├── inventory/
│   └── hosts                       # Ansible inventory with all groups
│
├── group_vars/                     # Group-specific variables
│   ├── all.yml                     # Global configuration (domains, users, Slurm config)
│   ├── ipa_server.yml              # FreeIPA server configuration
│   └── ipa_clients.yml             # FreeIPA client configuration
│
└── roles/                          # Ansible roles directory
    ├── common/                     # Base system configuration
    │   ├── tasks/main.yml          # Common setup tasks
    │   ├── handlers/main.yml       # Service restart handlers
    │   ├── vars/main.yml           # Common package definitions
    │   └── templates/hosts.j2      # /etc/hosts template
    │
    ├── freeipa-server/             # FreeIPA server role
    │   ├── tasks/
    │   │   ├── main.yml            # Main server tasks
    │   │   ├── install.yml         # IPA server installation
    │   │   └── dns.yml             # DNS records configuration
    │   ├── handlers/main.yml       # IPA service handlers
    │   ├── vars/main.yml           # Server package definitions
    │   └── defaults/main.yml       # Default configuration values
    │
    ├── freeipa-client/             # FreeIPA client role
    │   ├── tasks/
    │   │   ├── main.yml            # Main client tasks
    │   │   └── join.yml            # Domain join operations
    │   ├── handlers/main.yml       # SSSD service handlers
    │   ├── vars/main.yml           # Client package definitions
    │   └── defaults/main.yml       # Default client configuration
    │
    ├── freeipa-users/              # User management role
    │   ├── tasks/
    │   │   ├── main.yml            # Main user management tasks
    │   │   ├── groups.yml          # Group creation tasks
    │   │   └── users.yml           # User creation tasks
    │   └── vars/main.yml           # User and group definitions
    │
    └── galaxyproject.slurm/        # Slurm workload manager role
        ├── tasks/                  # Slurm installation and configuration
        ├── templates/              # Slurm configuration templates
        ├── handlers/               # Slurm service management
        └── defaults/               # Default Slurm settings
```

## 🚀 Quick Start

### Prerequisites

- **VirtualBox** installed (6.1+)
- **Vagrant** installed (2.2+)
- **Ansible** installed (2.9+)
- At least **8GB RAM** available for VMs
- **20GB disk space** for all VMs

### 1. Clone and Setup

```bash
git clone <repository-url>
cd FreeIPA
```

### 2. Install Ansible Dependencies

```bash
# Install required collections
ansible-galaxy collection install -r requirements.yml

# Install Slurm role
ansible-galaxy install galaxyproject.slurm
```

### 3. Deploy the Complete HPC Cluster

```bash
# Deploy everything (15-20 minutes)
vagrant up

# This will:
# ✅ Create 3 VMs with proper networking
# ✅ Install and configure FreeIPA server with DNS
# ✅ Enroll compute nodes to the domain
# ✅ Create HPC users and groups
# ✅ Install and configure Slurm workload manager
# ✅ Setup MariaDB for job accounting
# ✅ Configure parallel job execution
```

### 4. Test the HPC Cluster

```bash
# Test FreeIPA authentication
chmod +x test_freipa.sh
./test_freipa.sh

# Test Slurm parallel computing
chmod +x test_slurm.sh
./test_slurm.sh
```

## 🔧 Configuration

### Default Settings

| Component | Value | Purpose |
|-----------|-------|---------|
| **Domain** | `hpc.lab` | FreeIPA domain |
| **Realm** | `HPC.LAB` | Kerberos realm |
| **Cluster Name** | `mgmt` | Slurm cluster identifier |
| **Admin Password** | `Admin123!` | FreeIPA admin |
| **Directory Manager** | `Directory123!` | LDAP admin |
| **HPC Users** | `hpcuser1`, `hpcuser2` | Test compute users |
| **User Password** | `TempPass123` | Default user password |

### VM Resources & Network

| Node | IP Address | RAM | CPU | Role |
|------|------------|-----|-----|------|
| **mgmt** | 192.168.56.10 | 4GB | 2 | FreeIPA Server + Slurm Controller |
| **compute1** | 192.168.56.11 | 2GB | 2 | Compute Node + Slurm Execution Host |
| **compute2** | 192.168.56.12 | 2GB | 2 | Compute Node + Slurm Execution Host |

### Slurm Configuration

| Setting | Value | Description |
|---------|-------|-------------|
| **Partition** | `compute` | Default job partition |
| **Scheduling** | `sched/backfill` | Advanced job scheduler |
| **Accounting** | MariaDB | Job tracking database |
| **Authentication** | Munge + Kerberos | Secure cluster communication |
| **Resource Selection** | `select/cons_tres` | Core-level resource allocation |

## 🧪 Testing & Verification

### 1. FreeIPA Authentication Test

```bash
./test_freipa.sh
```

Verifies:
- ✅ User existence on all nodes
- ✅ Valid password authentication  
- ✅ Invalid password rejection
- ✅ User login capability
- ✅ Group membership
- ✅ Cross-node authentication

### 2. Slurm Parallel Computing Test

```bash
./test_slurm.sh
```

Demonstrates:
- ✅ Job submission to Slurm scheduler
- ✅ Multi-node job distribution
- ✅ Parallel task execution
- ✅ Resource allocation and management
- ✅ Job completion and cleanup

### 3. Manual HPC Workflow Test

```bash
# SSH to management node
vagrant ssh mgmt

# Switch to HPC user
sudo su - hpcuser1

# Submit a parallel job
cat << 'EOF' > parallel_test.sh
#!/bin/bash
#SBATCH --job-name=manual_test
#SBATCH --ntasks=4
#SBATCH --nodes=2
#SBATCH --partition=compute
#SBATCH --time=00:05:00

echo "=== Parallel Computation ==="
srun hostname
srun -n 4 echo "Task $SLURM_PROCID running on $(hostname)"
EOF

sbatch parallel_test.sh

# Monitor job
squeue
scontrol show nodes
```

## 🔒 Security & Authentication

### Identity Management
- **FreeIPA Server** - Centralized user/group management
- **Kerberos v5** - Strong authentication protocol
- **SSSD Integration** - Cached authentication on compute nodes
- **TLS Encryption** - All communications encrypted

### Access Control
- **Role-Based Access** - Only HPC users can submit jobs
- **Resource Quotas** - Configurable per-user limits
- **Audit Logging** - Complete job and access tracking
- **Network Isolation** - Private cluster network

### Slurm Security
- **Munge Authentication** - Secure inter-node communication
- **Prolog/Epilog Scripts** - Job environment validation
- **Account Enforcement** - Jobs must belong to valid accounts
- **Resource Isolation** - Process and memory separation

## 🛠️ Management Commands

### Cluster Operations

```bash
# Start the entire cluster
vagrant up

# Restart services only (faster)
vagrant provision

# SSH to specific nodes
vagrant ssh mgmt      # Management + Slurm controller
vagrant ssh compute1  # Compute node 1
vagrant ssh compute2  # Compute node 2

# Stop cluster
vagrant halt

# Destroy and rebuild
vagrant destroy -f && vagrant up
```

### Slurm Administration

```bash
# SSH to management node
vagrant ssh mgmt

# Check cluster status
sinfo -Nel                    # Node status
squeue                        # Job queue
sacct                         # Job history
scontrol show config          # Cluster configuration

# Node management
scontrol show nodes           # Detailed node info
scontrol update NodeName=compute1 State=DRAIN Reason="maintenance"
scontrol update NodeName=compute1 State=RESUME

# User management
sacctmgr list accounts        # Show accounts
sacctmgr list users           # Show users
sacctmgr add user newuser account=hpc-account
```

### FreeIPA Administration

```bash
# SSH to management node
vagrant ssh mgmt

# Authenticate as admin
kinit admin

# User management
ipa user-find                 # List all users
ipa user-add testuser --first Test --last User
ipa user-show hpcuser1        # User details

# Group management
ipa group-find                # List groups
ipa group-add-member hpc-users --users=newuser

# Service status
sudo ipactl status            # IPA service status
sudo systemctl status ipa     # SystemD status
```

## 🚀 Production Deployment

### Scaling the Cluster

1. **Add Compute Nodes**:
```ruby
# Edit Vagrantfile - add new nodes to NODES array
{ name: "compute3", ip: "192.168.56.13", mem: 2048 },
{ name: "compute4", ip: "192.168.56.14", mem: 2048 }
```

2. **Update Inventory**:
```ini
# Add to inventory/hosts
[slurmexechosts]
compute1.hpc.lab
compute2.hpc.lab
compute3.hpc.lab
compute4.hpc.lab
```

3. **Update Slurm Configuration**:
```yaml
# Add to group_vars/all.yml
slurm_nodes:
  - name: compute3
    NodeAddr: 192.168.56.13
    CPUs: 2
    RealMemory: 1900
```

### Performance Tuning

```yaml
# Edit group_vars/all.yml for production
slurm_config:
  # Increase timeouts for large jobs
  SlurmdTimeout: 600
  SlurmctldTimeout: 600
  
  # Enable advanced scheduling
  SchedulerType: sched/backfill
  SchedulerParameters: bf_max_job_test=1000
  
  # Resource allocation
  SelectType: select/cons_tres
  SelectTypeParameters: CR_Core_Memory
  
  # Job control
  MaxJobCount: 10000
  MaxArraySize: 10000
```

## 🐛 Troubleshooting

### Common Issues

**1. Nodes showing as DOWN/DRAINED**
```bash
# Check node status
vagrant ssh mgmt -c "scontrol show nodes"

# Resume nodes
vagrant ssh mgmt -c "scontrol update NodeName=compute1,compute2 State=RESUME"

# Check logs
vagrant ssh compute1 -c "sudo tail -f /var/log/slurm/slurmd.log"
```

**2. Jobs stuck in PENDING state**
```bash
# Check why jobs are pending
vagrant ssh mgmt -c "squeue -u hpcuser1 --start"

# Check resource availability
vagrant ssh mgmt -c "sinfo -Nel"

# Check account associations
vagrant ssh mgmt -c "sacctmgr list associations"
```

**3. Authentication failures**
```bash
# Test FreeIPA authentication
vagrant ssh compute1 -c "kinit hpcuser1"

# Check SSSD status
vagrant ssh compute1 -c "sudo systemctl status sssd"

# Restart authentication services
vagrant ssh compute1 -c "sudo systemctl restart sssd"
```

**4. Service startup issues**
```bash
# Check all Slurm services
vagrant ssh mgmt -c "sudo systemctl status slurmctld slurmdbd"
vagrant ssh compute1 -c "sudo systemctl status slurmd"

# Restart in correct order
vagrant ssh mgmt -c "sudo systemctl restart slurmdbd slurmctld"
vagrant ssh compute1 -c "sudo systemctl restart slurmd"
vagrant ssh compute2 -c "sudo systemctl restart slurmd"
```

### Debug Scripts

```bash
# Quick cluster fix
./fix_slurm_nodes.sh

# Comprehensive debugging
./debug_slurm.sh
```

## 📊 Monitoring & Logging

### Log Locations

| Service | Location | Purpose |
|---------|----------|---------|
| **Slurmctld** | `/var/log/slurm/slurmctld.log` | Controller logs |
| **Slurmd** | `/var/log/slurm/slurmd.log` | Compute node logs |
| **Slurmdbd** | `/var/log/slurm/slurmdbd.log` | Database logs |
| **FreeIPA** | `/var/log/ipaserver-install.log` | IPA installation |
| **SSSD** | `/var/log/sssd/` | Authentication logs |

### Key Metrics

```bash
# Cluster utilization
sinfo -o "%n %t %c %m %e %f"

# Job statistics
sacct --format=JobID,JobName,Partition,Account,AllocCPUS,State,ExitCode

# User activity
sreport user top start=2024-01-01 end=now
```

