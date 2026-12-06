#!/usr/bin/env bash
# Déploiement complet en une commande : infrastructure, configuration, tests.
# Exemple (port 8080 déjà pris) : ./deploy.sh -e portal_public_port=8081
set -euo pipefail
cd "$(dirname "$0")"

ansible-playbook infra.yml "$@"            # réseau, images, 4 conteneurs
./run.sh ansible-playbook site.yml         # configuration des conteneurs
./run.sh ansible-playbook test.yml         # vérifications
