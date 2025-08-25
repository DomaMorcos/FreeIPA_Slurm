#!/bin/bash
# filepath: /home/doma/Desktop/DevOps/FreeIPA/test_slurm.sh

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo "=========================================="
echo "   Simple Slurm HPC Test Script"
echo "=========================================="

echo
echo "1. Testing Slurm Service Status..."
echo "Command: systemctl status slurmctld"
echo "=========================================="
vagrant ssh mgmt -c "sudo systemctl status slurmctld --no-pager"

echo
echo "Command: systemctl status slurmd"
echo "=========================================="
vagrant ssh compute1 -c "sudo systemctl status slurmd --no-pager"
vagrant ssh compute2 -c "sudo systemctl status slurmd --no-pager"

echo
echo "2. Testing Munge Authentication..."
echo "Command: munge -n | unmunge"
echo "=========================================="
vagrant ssh mgmt -c "munge -n | unmunge && echo 'SUCCESS: Munge working on mgmt' || echo 'FAILED: Munge not working on mgmt'"
vagrant ssh compute1 -c "munge -n | unmunge && echo 'SUCCESS: Munge working on compute1' || echo 'FAILED: Munge not working on compute1'"
vagrant ssh compute2 -c "munge -n | unmunge && echo 'SUCCESS: Munge working on compute2' || echo 'FAILED: Munge not working on compute2'"

echo
echo "3. Testing Slurm Cluster Information..."
echo "Command: sinfo"
echo "=========================================="
vagrant ssh mgmt -c "sinfo"

echo
echo "Command: scontrol show nodes"
echo "=========================================="
vagrant ssh mgmt -c "scontrol show nodes"

echo
echo "Command: scontrol show partitions"
echo "=========================================="
vagrant ssh mgmt -c "scontrol show partitions"

echo
echo "4. Testing Node States..."
echo "Command: scontrol show node compute1"
echo "=========================================="
vagrant ssh mgmt -c "scontrol show node compute1"

echo
echo "Command: scontrol show node compute2"
echo "=========================================="
vagrant ssh mgmt -c "scontrol show node compute2"

echo
echo "5. Testing Job Submission (as root)..."
echo "Command: sbatch simple job"
echo "=========================================="
vagrant ssh mgmt -c "echo '#!/bin/bash
#SBATCH --job-name=test_job
#SBATCH --output=test_job_%j.out
#SBATCH --ntasks=1
#SBATCH --time=00:01:00
#SBATCH --partition=compute

echo \"Hello from Slurm job on node: \$(hostname)\"
echo \"Current date: \$(date)\"
echo \"Current user: \$(whoami)\"
sleep 10
echo \"Job completed successfully\"' > /tmp/test_job.sh && sbatch /tmp/test_job.sh"

echo
echo "6. Testing Job Queue..."
echo "Command: squeue"
echo "=========================================="
vagrant ssh mgmt -c "squeue"

echo
echo "7. Testing with FreeIPA User (hpcuser1)..."
echo "Command: Test job submission as hpcuser1"
echo "=========================================="
vagrant ssh mgmt -c "sudo su - hpcuser1 -c 'echo \"#!/bin/bash
#SBATCH --job-name=hpcuser1_job
#SBATCH --output=hpcuser1_job_%j.out
#SBATCH --ntasks=1
#SBATCH --time=00:01:00
#SBATCH --partition=compute

echo \\\"Hello from hpcuser1 job on node: \\\$(hostname)\\\"
echo \\\"Current user: \\\$(whoami)\\\"
echo \\\"Home directory: \\\$(pwd)\\\"
whoami
id
sleep 5
echo \\\"FreeIPA user job completed\\\"\" > /tmp/hpcuser1_job.sh && sbatch /tmp/hpcuser1_job.sh'"

echo
echo "8. Testing with FreeIPA User (hpcuser2)..."
echo "Command: Test job submission as hpcuser2"
echo "=========================================="
vagrant ssh mgmt -c "sudo su - hpcuser2 -c 'echo \"#!/bin/bash
#SBATCH --job-name=hpcuser2_job
#SBATCH --output=hpcuser2_job_%j.out
#SBATCH --ntasks=1
#SBATCH --time=00:01:00
#SBATCH --partition=compute

echo \\\"Hello from hpcuser2 job on node: \\\$(hostname)\\\"
echo \\\"Current user: \\\$(whoami)\\\"
echo \\\"Groups: \\\$(groups)\\\"
getent passwd \\\$(whoami)
sleep 5
echo \\\"FreeIPA user job completed\\\"\" > /tmp/hpcuser2_job.sh && sbatch /tmp/hpcuser2_job.sh'"

echo
echo "9. Checking All Jobs in Queue..."
echo "Command: squeue -u all"
echo "=========================================="
vagrant ssh mgmt -c "squeue"

echo
echo "10. Testing Interactive Job..."
echo "Command: srun hostname"
echo "=========================================="
vagrant ssh mgmt -c "timeout 30 srun --partition=compute hostname || echo 'Interactive job test completed'"

echo
echo "11. Testing Job History..."
echo "Command: sacct (if available)"
echo "=========================================="
vagrant ssh mgmt -c "sacct --format=JobID,JobName,User,State,ExitCode,Start,End,NodeList || echo 'Accounting not configured (normal for basic setup)'"

echo
echo "12. Testing Cross-Node Authentication..."
echo "Command: Test FreeIPA user can submit from compute nodes"
echo "=========================================="
vagrant ssh compute1 -c "sudo su - hpcuser1 -c 'echo \"Test from compute1 as hpcuser1: \$(whoami)\" && echo \"#!/bin/bash
echo \\\"Job from compute1 node by hpcuser1\\\"
hostname
whoami\" > /tmp/remote_job.sh && sbatch /tmp/remote_job.sh'"

echo
echo "13. Final Cluster Status..."
echo "Command: sinfo -N -l"
echo "=========================================="
vagrant ssh mgmt -c "sinfo -N -l"

echo
echo "14. Configuration Files Check..."
echo "Command: Check slurm.conf"
echo "=========================================="
vagrant ssh mgmt -c "sudo head -20 /etc/slurm/slurm.conf"

echo
echo "15. Log Files Check..."
echo "Command: Check slurmctld logs"
echo "=========================================="
vagrant ssh mgmt -c "sudo tail -10 /var/log/slurm/slurmctld.log 2>/dev/null || echo 'Slurmctld log not found or different location'"

echo
echo "Command: Check slurmd logs"
echo "=========================================="
vagrant ssh compute1 -c "sudo tail -10 /var/log/slurm/slurmd.log 2>/dev/null || echo 'Slurmd log not found or different location'"

echo
echo "=========================================="
echo "   Slurm Test Complete"
echo "=========================================="
echo
echo "Key Points to Verify:"
echo "✓ Slurm services are running on all nodes"
echo "✓ Munge authentication works across cluster"
echo "✓ Nodes are visible and available to scheduler"
echo "✓ Jobs can be submitted and executed"
echo "✓ FreeIPA users can submit jobs"
echo "✓ Jobs execute on compute nodes"
echo "✓ Cross-node user authentication works"
echo
echo "If any jobs are still running, wait a few minutes and check:"
echo "  vagrant ssh mgmt -c 'squeue'"
echo "  vagrant ssh mgmt -c 'ls -la /home/hpcuser*/*.out'"
echo
echo "To check job output files:"
echo "  vagrant ssh mgmt -c 'sudo cat /home/hpcuser1/hpcuser1_job_*.out'"
echo "  vagrant ssh mgmt -c 'sudo cat /home/hpcuser2/hpcuser2_job_*.out'"