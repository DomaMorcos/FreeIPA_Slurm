#!/bin/bash
set -e

echo "==== Slurm Cluster Debug Script ===="

# 1. Check slurm.conf on all nodes
for node in mgmt compute1 compute2; do
  echo
  echo "[$node] /etc/slurm/slurm.conf:"
  vagrant ssh $node -c "cat /etc/slurm/slurm.conf || echo 'NOT FOUND'"
done

# 2. Check hostname and IP on all nodes
for node in mgmt compute1 compute2; do
  echo
  echo "[$node] Hostname and IP:"
  vagrant ssh $node -c "hostname; hostname -f; hostname -i"
done

# 3. Check slurmd and slurmctld status
for node in mgmt compute1 compute2; do
  echo
  echo "[$node] slurmd status:"
  vagrant ssh $node -c "systemctl status slurmd --no-pager || echo 'slurmd not running'"
done
echo
echo "[mgmt] slurmctld status:"
vagrant ssh mgmt -c "systemctl status slurmctld --no-pager || echo 'slurmctld not running'"

# 4. Check /var/log/slurm permissions
for node in mgmt compute1 compute2; do
  echo
  echo "[$node] /var/log/slurm permissions:"
  vagrant ssh $node -c "ls -ld /var/log/slurm || echo 'NOT FOUND'"
done

# 5. Check slurmd.log and slurmctld.log
for node in compute1 compute2; do
  echo
  echo "[$node] slurmd.log (last 20 lines):"
  vagrant ssh $node -c "sudo tail -20 /var/log/slurm/slurmd.log 2>/dev/null || echo 'No slurmd.log'"
done
echo
echo "[mgmt] slurmctld.log (last 20 lines):"
vagrant ssh mgmt -c "sudo tail -20 /var/log/slurm/slurmctld.log 2>/dev/null || echo 'No slurmctld.log'"

# 6. Check UID/GID of slurm user
for node in mgmt compute1 compute2; do
  echo
  echo "[$node] slurm user:"
  vagrant ssh $node -c "getent passwd slurm; getent group slurm"
done

# 7. Check node registration from controller
echo
echo "[mgmt] scontrol show nodes:"
vagrant ssh mgmt -c "scontrol show nodes"

echo
echo "[mgmt] sinfo -N -l:"
vagrant ssh mgmt -c "sinfo -N -l"

echo "==== End of Debug Script ===="