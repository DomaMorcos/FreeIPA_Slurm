#!/bin/bash

echo "=========================================="
echo "   Slurm Access Control Test"
echo "=========================================="

# Force nodes to be available first
vagrant ssh mgmt -c "sudo scontrol update NodeName=compute1 State=IDLE"
vagrant ssh mgmt -c "sudo scontrol update NodeName=compute2 State=IDLE"

echo
echo "1. Testing FreeIPA User Access (SHOULD WORK)..."
echo "=========================================="
vagrant ssh mgmt -c "sudo su - hpcuser1 -c 'echo \"#!/bin/bash
echo \\\"Hello from authorized FreeIPA user: \\\$(whoami)\\\"
hostname\" > /tmp/authorized_job.sh && sbatch --partition=compute /tmp/authorized_job.sh'"

echo
echo "2. Testing Vagrant User Access (SHOULD BE DENIED)..."
echo "=========================================="
vagrant ssh mgmt -c "echo '#!/bin/bash
echo \"Hello from vagrant user\"
hostname' > /tmp/unauthorized_job.sh && sbatch --partition=compute /tmp/unauthorized_job.sh"

echo
echo "3. Testing Root User Access (SHOULD BE DENIED)..."
echo "=========================================="
vagrant ssh mgmt -c "sudo bash -c 'echo \"#!/bin/bash
echo \\\"Hello from root user\\\"
hostname\" > /tmp/root_job.sh && sbatch --partition=compute /tmp/root_job.sh'"

echo
echo "4. Checking Job Queue..."
echo "=========================================="
vagrant ssh mgmt -c "squeue"

echo
echo "5. Checking Group Membership..."
echo "=========================================="
vagrant ssh mgmt -c "getent group hpc-users"