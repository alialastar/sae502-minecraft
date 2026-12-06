#!/bin/bash
# Démarrage d'un conteneur : prépare sshd, autorise la clé d'Ansible, lance sshd.
set -e

mkdir -p /run/sshd
ssh-keygen -A >/dev/null          # génère les clés d'hôte si absentes

# La clé publique d'Ansible est fournie par la variable AUTH_KEY.
if [ -n "$AUTH_KEY" ]; then
    install -d -m 700 /root/.ssh
    echo "$AUTH_KEY" > /root/.ssh/authorized_keys
    chmod 600 /root/.ssh/authorized_keys
fi

# sshd au premier plan = processus principal du conteneur
exec /usr/sbin/sshd -D -e
