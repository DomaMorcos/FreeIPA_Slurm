# #!/bin/bash

# echo "=========================================="
# echo "   Minimal Slurm Cluster Test with Debug"
# echo "=========================================="

# echo
# echo "0. Clean up and check current state..."
# vagrant ssh mgmt -c "sudo su - hpcuser1 -c 'scancel -u hpcuser1' || true"

# echo
# echo "1. Check node states in detail..."
# vagrant ssh mgmt -c "scontrol show nodes"

# echo
# echo "2. Check slurm services status..."
# echo "=== MGMT Node Services ==="
# vagrant ssh mgmt -c "sudo systemctl status slurmctld --no-pager -l"
# echo
# echo "=== Compute1 Services ==="
# vagrant ssh compute1 -c "sudo systemctl status slurmd --no-pager -l"
# echo
# echo "=== Compute2 Services ==="
# vagrant ssh compute2 -c "sudo systemctl status slurmd --no-pager -l"

# echo
# echo "3. Check slurm configuration files..."
# echo "=== Slurm Config on MGMT ==="
# vagrant ssh mgmt -c "sudo grep -E '^(ClusterName|NodeName|PartitionName|Prolog)' /etc/slurm/slurm.conf"
# echo
# echo "=== Slurm Config on Compute1 ==="
# vagrant ssh compute1 -c "sudo grep -E '^(ClusterName|NodeName|PartitionName|Prolog)' /etc/slurm/slurm.conf"

# echo
# echo "4. Check log files for errors..."
# echo "=== Slurmctld log (last 20 lines) ==="
# vagrant ssh mgmt -c "sudo tail -20 /var/log/slurmctld.log 2>/dev/null || echo 'No slurmctld.log found'"
# echo
# echo "=== Slurmd log Compute1 (last 20 lines) ==="
# vagrant ssh compute1 -c "sudo tail -20 /var/log/slurmd.log 2>/dev/null || echo 'No slurmd.log found on compute1'"
# echo
# echo "=== Slurmd log Compute2 (last 20 lines) ==="
# vagrant ssh compute2 -c "sudo tail -20 /var/log/slurmd.log 2>/dev/null || echo 'No slurmd.log found on compute2'"

# echo
# echo "5. Check munge authentication..."
# echo "=== Munge test from mgmt to compute1 ==="
# vagrant ssh mgmt -c "munge -n | vagrant ssh compute1 -c 'unmunge' || echo 'Munge auth failed'"
# echo
# echo "=== Munge test from mgmt to compute2 ==="
# vagrant ssh mgmt -c "munge -n | vagrant ssh compute2 -c 'unmunge' || echo 'Munge auth failed'"

# echo
# echo "6. Check file permissions..."
# echo "=== /var/spool/slurm permissions ==="
# vagrant ssh mgmt -c "sudo ls -la /var/spool/slurm/"
# vagrant ssh compute1 -c "sudo ls -la /var/spool/slurm/ 2>/dev/null || echo 'No /var/spool/slurm on compute1'"
# vagrant ssh compute2 -c "sudo ls -la /var/spool/slurm/ 2>/dev/null || echo 'No /var/spool/slurm on compute2'"

# echo
# echo "7. Test direct slurmd communication..."
# echo "=== Check if compute nodes can reach mgmt ==="
# vagrant ssh compute1 -c "ping -c 2 192.168.56.10 || echo 'Cannot ping mgmt from compute1'"
# vagrant ssh compute2 -c "ping -c 2 192.168.56.10 || echo 'Cannot ping mgmt from compute2'"

# echo
# echo "8. Check prolog script details..."
# echo "=== Prolog script permissions ==="
# vagrant ssh compute1 -c "sudo ls -la /usr/local/bin/check_home_prolog.sh"
# vagrant ssh compute2 -c "sudo ls -la /usr/local/bin/check_home_prolog.sh"

# echo
# echo "9. Try to manually start a simple job to see errors..."
# echo "=== Manual job submission test ==="
# vagrant ssh mgmt -c 'sudo su - hpcuser1 -c "echo \"#!/bin/bash
# echo Hello from \$(hostname)
# \" > /home/hpcuser1/manual_test.sh && chmod +x /home/hpcuser1/manual_test.sh"'

# echo "=== Submit manual test job ==="
# vagrant ssh mgmt -c 'sudo su - hpcuser1 -c "sbatch --job-name=manual_test --output=/home/hpcuser1/manual_test_%j.out --ntasks=1 --nodes=1 --partition=compute --time=00:01:00 /home/hpcuser1/manual_test.sh"'

# echo
# echo "10. Monitor the manual job closely..."
# sleep 5
# for i in {1..10}; do
#   echo "--- Manual Job Check $i ---"
#   vagrant ssh mgmt -c "sudo su - hpcuser1 -c 'squeue -u hpcuser1'"
#   vagrant ssh mgmt -c "scontrol show nodes | grep -E '(NodeName|State)'"
  
#   # Check if job completed
#   if ! vagrant ssh mgmt -c "sudo su - hpcuser1 -c 'squeue -u hpcuser1 | grep -v JOBID | grep -q .'" 2>/dev/null; then
#     echo "Manual job finished, checking output..."
#     vagrant ssh mgmt -c "sudo cat /home/hpcuser1/manual_test_*.out 2>/dev/null || echo 'No output file'"
#     break
#   fi
  
#   sleep 3
# done

# echo
# echo "11. Check for any error messages in job details..."
# vagrant ssh mgmt -c "sudo su - hpcuser1 -c 'scontrol show job \$(squeue -u hpcuser1 -h -o %i | head -1)' 2>/dev/null || echo 'No job details available'"

# echo
# echo "12. Final log check after job attempt..."
# echo "=== Latest slurmctld errors ==="
# vagrant ssh mgmt -c "sudo grep -i error /var/log/slurmctld.log | tail -10 || echo 'No errors in slurmctld.log'"
# echo
# echo "=== Latest slurmd errors on compute1 ==="
# vagrant ssh compute1 -c "sudo grep -i error /var/log/slurmd.log | tail -10 2>/dev/null || echo 'No errors in slurmd.log on compute1'"
# echo
# echo "=== Latest slurmd errors on compute2 ==="
# vagrant ssh compute2 -c "sudo grep -i error /var/log/slurmd.log | tail -10 2>/dev/null || echo 'No errors in slurmd.log on compute2'"

# echo
# echo "=========================================="
# echo "   Debug Complete"
# echo "=========================================="
#!/bin/bash
# Quick fix for Slurm configuration issues

echo "=== Fixing Slurm Configuration Issues ==="

echo "1. Creating missing log directories..."
for node in mgmt compute1 compute2; do
  vagrant ssh $node -c "sudo mkdir -p /var/log/slurm && sudo chown slurm:slurm /var/log/slurm"
done

echo "2. Copying correct slurm.conf from compute1 to mgmt..."
vagrant ssh compute1 -c "sudo cat /etc/slurm/slurm.conf" > /tmp/slurm.conf
vagrant ssh mgmt -c "sudo tee /etc/slurm/slurm.conf" < /tmp/slurm.conf

echo "3. Restarting all Slurm services..."
vagrant ssh mgmt -c "sudo systemctl restart slurmctld slurmdbd"
vagrant ssh compute1 -c "sudo systemctl restart slurmd"
vagrant ssh compute2 -c "sudo systemctl restart slurmd"

echo "4. Waiting for services to stabilize..."
sleep 10

echo "5. Resuming all nodes..."
vagrant ssh mgmt -c "sudo scontrol update NodeName=compute1,compute2 State=RESUME"

echo "6. Checking node status..."
vagrant ssh mgmt -c "scontrol show nodes | grep State"

echo "=== Fix Complete ==="