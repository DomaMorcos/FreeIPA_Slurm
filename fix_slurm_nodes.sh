#!/bin/bash
# fix_slurm_nodes.sh

echo "=== Fixing Slurm Compute Nodes ==="

echo "1. Checking connectivity..."
vagrant ssh mgmt -c "ping -c 2 192.168.56.11"
vagrant ssh mgmt -c "ping -c 2 192.168.56.12"

echo "2. Restarting slurmd services..."
vagrant ssh compute1 -c "sudo systemctl restart slurmd"
vagrant ssh compute2 -c "sudo systemctl restart slurmd"

echo "3. Opening firewall ports..."
vagrant ssh compute1 -c "sudo firewall-cmd --permanent --add-port=6818/tcp && sudo firewall-cmd --reload"
vagrant ssh compute2 -c "sudo firewall-cmd --permanent --add-port=6818/tcp && sudo firewall-cmd --reload"

echo "4. Ensuring slurm.conf is synchronized..."
vagrant ssh mgmt -c "sudo cat /etc/slurm/slurm.conf" > /tmp/slurm.conf
vagrant ssh compute1 -c "sudo tee /etc/slurm/slurm.conf" < /tmp/slurm.conf
vagrant ssh compute2 -c "sudo tee /etc/slurm/slurm.conf" < /tmp/slurm.conf

echo "5. Restarting services after config sync..."
vagrant ssh compute1 -c "sudo systemctl restart slurmd"
vagrant ssh compute2 -c "sudo systemctl restart slurmd"
vagrant ssh mgmt -c "sudo systemctl restart slurmctld"

echo "6. Waiting for services to stabilize..."
sleep 10

echo "7. Resuming nodes..."
vagrant ssh mgmt -c "sudo scontrol update NodeName=compute1,compute2 State=RESUME"

echo "8. Checking final status..."
vagrant ssh mgmt -c "scontrol show nodes | grep State"

echo "=== Fix Complete ==="
