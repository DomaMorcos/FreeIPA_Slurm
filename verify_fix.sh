#!/bin/bash
# filepath: verify_slurm_fix.sh

NODES=("mgmt" "compute1" "compute2")
EXPECTED_UID=387
EXPECTED_GID=387

echo "=========================================="
echo "  Slurm Cluster UID/GID & Logdir Fix Test"
echo "=========================================="

# 1. Check and fix slurm user/group UID/GID
for node in "${NODES[@]}"; do
  echo "[$node] Checking slurm user/group UID/GID..."
  uid=$(vagrant ssh $node -c "id -u slurm" 2>/dev/null | tr -d '\r')
  gid=$(vagrant ssh $node -c "id -g slurm" 2>/dev/null | tr -d '\r')
  if [[ "$uid" != "$EXPECTED_UID" || "$gid" != "$EXPECTED_GID" ]]; then
    echo "[$node] slurm user/group mismatch (UID=$uid, GID=$gid). Fixing..."
    vagrant ssh $node -c "sudo systemctl stop slurmd || true"
    vagrant ssh $node -c "sudo systemctl stop slurmctld || true"
    vagrant ssh $node -c "sudo userdel -r slurm || true"
    vagrant ssh $node -c "sudo groupdel slurm || true"
    vagrant ssh $node -c "sudo groupadd -g $EXPECTED_GID slurm"
    vagrant ssh $node -c "sudo useradd -u $EXPECTED_UID -g $EXPECTED_GID -r -s /bin/bash -d /home/slurm slurm"
  else
    echo "[$node] slurm user/group UID/GID OK"
  fi
done

# 2. Check and fix /var/log/slurm permissions
for node in "${NODES[@]}"; do
  echo "[$node] Ensuring /var/log/slurm is owned by slurm:slurm..."
  vagrant ssh $node -c "sudo mkdir -p /var/log/slurm && sudo chown slurm:slurm /var/log/slurm && sudo chmod 755 /var/log/slurm"
done

# 3. Restart Munge and Slurm services
for node in compute1 compute2; do
  echo "[$node] Restarting munge and slurmd..."
  vagrant ssh $node -c "sudo systemctl restart munge"
  vagrant ssh $node -c "sudo systemctl restart slurmd"
done
echo "[mgmt] Restarting munge and slurmctld..."
vagrant ssh mgmt -c "sudo systemctl restart munge"
vagrant ssh mgmt -c "sudo systemctl restart slurmctld"

# 4. Wait a few seconds for nodes to register
sleep 10

# 5. Check node registration
echo
echo "=========================================="
echo "  Slurm Node Registration Status"
echo "=========================================="
vagrant ssh mgmt -c "scontrol show nodes"
vagrant ssh mgmt -c "sinfo -N -l"

echo
echo "=========================================="
echo "  Verification Complete"
echo "=========================================="
echo
echo "If you now see compute1 and compute2 in the node list, the issue is fixed!"
echo "If not, check /var/log/slurm/slurmd.log and /var/log/slurm/slurmctld.log for errors."
