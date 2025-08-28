#!/bin/bash
# filepath: diagnose_hpc.sh

NODES=("mgmt" "compute1" "compute2")

echo "=========================================="
echo "  HPC Cluster Diagnostic Script"
echo "=========================================="

# 1. Check Slurm and Munge services
for node in "${NODES[@]}"; do
  echo
  echo "[$node] Checking Slurm and Munge services..."
  vagrant ssh $node -c "systemctl status slurmd --no-pager || echo 'slurmd not running'"
  vagrant ssh $node -c "systemctl status munge --no-pager || echo 'munge not running'"
done
echo
echo "[mgmt] Checking slurmctld and slurmdbd..."
vagrant ssh mgmt -c "systemctl status slurmctld --no-pager || echo 'slurmctld not running'"
vagrant ssh mgmt -c "systemctl status slurmdbd --no-pager || echo 'slurmdbd not running'"
vagrant ssh mgmt -c "systemctl status mariadb --no-pager || echo 'mariadb not running'"

# 2. Check MariaDB and Slurm DB user
echo
echo "[mgmt] Checking MariaDB and Slurm DB user..."
vagrant ssh mgmt -c "sudo mysql -u slurm -pslurm123 -e 'SHOW DATABASES;' || echo 'Slurm DB user or DB missing'"
vagrant ssh mgmt -c \"sudo mysql -u slurm -pslurm123 -e 'USE slurm_acct_db; SHOW TABLES;' || echo 'slurm_acct_db missing or empty'\"

# 3. Check Munge key consistency
echo
echo "Checking Munge key consistency..."
vagrant ssh mgmt -c "sha256sum /etc/munge/munge.key"
vagrant ssh compute1 -c "sha256sum /etc/munge/munge.key"
vagrant ssh compute2 -c "sha256sum /etc/munge/munge.key"

# 4. Check FreeIPA user visibility and authentication
echo
echo "Checking FreeIPA users on all nodes..."
for node in "${NODES[@]}"; do
  vagrant ssh $node -c "getent passwd hpcuser1 || echo 'hpcuser1 not found'"
  vagrant ssh $node -c "getent passwd hpcuser2 || echo 'hpcuser2 not found'"
done

echo
echo "Testing FreeIPA user authentication on compute1..."
vagrant ssh compute1 -c "echo 'TempPass123' | kinit hpcuser1 && echo 'SUCCESS: hpcuser1 can kinit' || echo 'FAILED: hpcuser1 cannot kinit'"

# 5. Check Slurm config and permissions
for node in "${NODES[@]}"; do
  echo
  echo "[$node] /etc/slurm/slurm.conf:"
  vagrant ssh $node -c "head -20 /etc/slurm/slurm.conf || echo 'NOT FOUND'"
  echo "[$node] /var/log/slurm permissions:"
  vagrant ssh $node -c "ls -ld /var/log/slurm || echo 'NOT FOUND'"
done

# 6. Check Slurm node and partition status
echo
echo "[mgmt] scontrol show nodes:"
vagrant ssh mgmt -c "scontrol show nodes"
echo
echo "[mgmt] scontrol show partitions:"
vagrant ssh mgmt -c "scontrol show partitions"
echo
echo "[mgmt] sinfo -N -l:"
vagrant ssh mgmt -c "sinfo -N -l"

# 7. Check slurmctld and slurmd logs
echo
echo "[mgmt] /var/log/slurm/slurmctld.log (last 40 lines):"
vagrant ssh mgmt -c "sudo tail -40 /var/log/slurm/slurmctld.log 2>/dev/null || echo 'No slurmctld.log'"
for node in compute1 compute2; do
  echo
  echo "[$node] /var/log/slurm/slurmd.log (last 40 lines):"
  vagrant ssh $node -c "sudo tail -40 /var/log/slurm/slurmd.log 2>/dev/null || echo 'No slurmd.log'"
done

# 8. Check slurmdbd log
echo
echo "[mgmt] /var/log/slurm/slurmdbd.log (last 40 lines):"
vagrant ssh mgmt -c "sudo tail -40 /var/log/slurm/slurmdbd.log 2>/dev/null || echo 'No slurmdbd.log'"

# 9. Check Slurm accounting associations
echo
echo "[mgmt] sacctmgr list associations:"
vagrant ssh mgmt -c "sacctmgr list associations format=User,Account --noheader || echo 'No associations'"

echo
echo "=========================================="
echo "  Diagnostics Complete"
echo "=========================================="
echo "If you see errors above, review the logs and outputs for details."