for r in update base hosts firewall ipa_server ipa_client ipa_users access; do
  mkdir -p roles/$r/{tasks,defaults}
done
mkdir -p roles/{update,base,hosts,firewall,ipa_server,ipa_client,ipa_users,access}/{tasks,defaults}
touch site.yml
for r in update base hosts firewall ipa_server ipa_client ipa_users access; do
  touch roles/$r/tasks/main.yml roles/$r/defaults/main.yml
done