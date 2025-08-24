# Create main files

touch site.yml
touch ansible.cfg
touch requirements.yml
touch README.md

# Create inventory directory
mkdir -p inventory
touch inventory/hosts

# Create group_vars directory
mkdir -p group_vars
touch group_vars/all.yml
touch group_vars/ipa_server.yml
touch group_vars/ipa_clients.yml

# Create host_vars directory
mkdir -p host_vars
touch host_vars/mgmt.yml
touch host_vars/compute1.yml
touch host_vars/compute2.yml

# Create roles directory structure
# Common role
mkdir -p roles/common/{tasks,handlers,vars,templates}
touch roles/common/tasks/main.yml
touch roles/common/handlers/main.yml
touch roles/common/vars/main.yml
touch roles/common/templates/hosts.j2

# FreeIPA Server role
mkdir -p roles/freeipa-server/{tasks,handlers,vars,defaults}
touch roles/freeipa-server/tasks/main.yml
touch roles/freeipa-server/tasks/install.yml
touch roles/freeipa-server/handlers/main.yml
touch roles/freeipa-server/vars/main.yml
touch roles/freeipa-server/defaults/main.yml

# FreeIPA Client role
mkdir -p roles/freeipa-client/{tasks,handlers,vars,defaults}
touch roles/freeipa-client/tasks/main.yml
touch roles/freeipa-client/tasks/join.yml
touch roles/freeipa-client/handlers/main.yml
touch roles/freeipa-client/vars/main.yml
touch roles/freeipa-client/defaults/main.yml

# FreeIPA Users role
mkdir -p roles/freeipa-users/{tasks,vars}
touch roles/freeipa-users/tasks/main.yml
touch roles/freeipa-users/tasks/groups.yml
touch roles/freeipa-users/tasks/users.yml
touch roles/freeipa-users/vars/main.yml
touch roles/freeipa-users/vars/groups.yml
touch roles/freeipa-users/vars/users.yml