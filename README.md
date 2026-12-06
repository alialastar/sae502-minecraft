# SAÉ 5.02 - Déploiement automatique d'un serveur Minecraft pour LAN party

Projet BUT3 R&T - Alia Abdedaime.

Déploiement en une commande, avec Ansible et Docker, d'un serveur Minecraft,
de son portail web et de ses sauvegardes.

## Architecture (4 conteneurs sur le réseau Docker infra_LAN_AL, 192.168.60.0/24)

- CT-manager (.10) : Ansible et Vault
- CT-web (.11) : Apache, portail web
- CT-mc (.21) : serveur Minecraft
- CT-backup (.30) : stockage des sauvegardes

## État d'avancement

Projet en cours de développement.
