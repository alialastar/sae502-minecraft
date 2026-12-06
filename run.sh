#!/usr/bin/env bash
# Lance une commande dans CT-manager, depuis le dépôt monté dans /sae502.
# Exemple : ./run.sh ansible-playbook site.yml
exec docker exec -w /sae502 -e ANSIBLE_CONFIG=/sae502/ansible.cfg ct-manager "$@"
