Vagrant.configure("2") do |config|
  IMAGE = "bento/rockylinux-9"
  NODES = [
    { name: "mgmt",     ip: "192.168.56.10", mem: 4096 },
    { name: "compute1", ip: "192.168.56.11", mem: 2048 },
    { name: "compute2", ip: "192.168.56.12", mem: 2048 }
  ]

  NODES.each_with_index do |vm, idx|
    config.vm.define vm[:name] do |node|
      node.vm.box = IMAGE
      node.vm.hostname = "#{vm[:name]}.hpc.lab"
      node.vm.network "private_network", ip: vm[:ip]
      
      node.vm.provider :virtualbox do |vb|
        vb.memory = vm[:mem]
        vb.cpus = 2
        vb.name = "hpc-#{vm[:name]}"
      end

      if idx == NODES.length - 1
        node.vm.provision :ansible do |ansible|
          ansible.playbook = "site.yml"
          ansible.limit = "all"
          ansible.verbose = "v"
          ansible.groups = {
            "ipa_server" => ["mgmt"],
            "ipa_clients" => ["compute1", "compute2"],
            "slurmservers" => ["mgmt"],
            "slurmexechosts" => ["compute1", "compute2"],
            "slurm:children" => ["slurmservers", "slurmexechosts"]
          }
        end
      end
    end
  end
end