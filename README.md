# SAÉ 5.02 - Déploiement automatique d'un serveur Minecraft pour LAN party

Projet BUT3 R&T - Alia Abdedaime.

## Objectif

Monter à la main un serveur de jeu, sa page d'accueil et ses sauvegardes prend
du temps et on peut facilement se tromper, surtout s'il faut tout refaire à
chaque soirée. Ce projet automatise tout avec Ansible, dans des conteneurs
Docker, en une seule commande.

## Architecture

Réseau Docker dédié `infra_LAN_AL` (192.168.60.0/24), 4 conteneurs
`ubuntu:26.04` avec sshd (sans systemd, les processus sont lancés par commande).

| Conteneur | IP | Rôle | Port publié |
|---|---|---|---|
| ct-manager | 192.168.60.10 | Ansible et Vault (pilote les autres) | - |
| ct-web | 192.168.60.11 | Apache, portail web | 8080 (vers 80) |
| ct-mc | 192.168.60.21 | Serveur Minecraft (Java, server.jar) | 25565 |
| ct-backup | 192.168.60.30 | Stockage des sauvegardes | - |

Volumes Docker : `sae502_mc_data` (monde Minecraft) et `sae502_backup_data`
(sauvegardes), qui survivent à la recréation des conteneurs.

Flux :

- ct-manager vers les 3 autres : SSH (22), par clé, pour Ansible
- joueurs vers ct-web : HTTP (80) ; joueurs vers ct-mc : 25565
- ct-mc vers ct-backup : rsync sur SSH, avec une clé dédiée, après le tar
- ct-backup vers ct-web : la date de la dernière sauvegarde, lue par le rôle portail

Ordre de déploiement (`site.yml`) : common sur tout, puis minecraft, puis
backup (destination puis source), puis portail (qui affiche la date de sauvegarde).

## Prérequis

Une machine avec Docker, Ansible, git et openssl :

    sudo apt install -y docker.io ansible python3-docker git openssl

## Lancement

    git clone <adresse du dépôt>
    cd sae502-minecraft

Secrets (le fichier de mot de passe du coffre n'est jamais versionné) :

    openssl rand -base64 18 > .vault_pass
    ansible-vault create group_vars/all/vault.yml   # y mettre : vault_rcon_password: "..."

Voir `group_vars/all/vault.yml.example` pour le format. Puis :

    ./deploy.sh

Si le port 8080 de la machine est déjà pris : `./deploy.sh -e portal_public_port=8081`.

Résultat : le portail est sur http://localhost:8080 et le serveur Minecraft
sur le port 25565.

## Commandes utiles

    ./run.sh ansible-playbook site.yml           # relancer la configuration (idempotent)
    ./run.sh ansible-playbook backup.yml         # sauvegarde à la demande
    ./run.sh ansible-playbook test.yml           # vérifications de bout en bout
    ./run.sh ansible-playbook restore_test.yml   # test de restauration
    ./run.sh ansible ct-mc -m command -a "mc-rcon list"   # commande RCON

`run.sh` lance une commande dans ct-manager, où le dépôt est monté.

## Structure du dépôt

    infra.yml            réseau, images, conteneurs (lancé sur la machine hôte)
    site.yml             déploiement complet (lancé depuis ct-manager)
    backup.yml           sauvegarde à la demande
    test.yml             tests de bout en bout
    restore_test.yml     test de restauration
    deploy.sh, run.sh    lancement
    inventory/hosts.yml  inventaire (3 groupes : web, mc, backup)
    group_vars/all/      variables (vars.yml) et secret chiffré (vault.yml)
    docker/              Dockerfile des images
    roles/common         paquets de base, sshd par clé uniquement
    roles/minecraft      Java, jar vérifié, EULA, configuration, RCON, démarrage
    roles/backup         sauvegarde RCON + tar + rsync + purge, côté mc et côté backup
    roles/portail        Apache et page HTML générée par modèle
    docs/                documentation

## Variables et sécurité

Toutes les valeurs configurables sont dans `group_vars/all/vars.yml` : on
change le comportement du déploiement sans modifier les tâches (version de
Minecraft, mémoire, port, durée de conservation des sauvegardes...).

Le seul secret, le mot de passe RCON, est dans `group_vars/all/vault.yml`,
chiffré avec Ansible Vault. `.vault_pass` et `keys/` (clés SSH) sont dans
`.gitignore`.

## Sauvegardes

`backup-world` (sur ct-mc) : RCON `save-off` puis `save-all flush`, tar du
monde, `save-on`, transfert rsync vers ct-backup, purge des archives de plus de
7 jours. Déclenchement : une première fois par `site.yml`, ensuite à la demande
avec `backup.yml`. `restore_test.yml` extrait la dernière archive dans un
dossier temporaire et vérifie la présence du monde.

## Limites connues

- Ansible se connecte en root par clé (pas d'utilisateur d'automatisation dédié).
- La vérification des empreintes SSH est désactivée (conteneurs recréés souvent).
- Pas de sauvegarde automatique planifiée (cron prévu en extension).
- Développé et testé sur Docker (Ubuntu/WSL) ; le déploiement sur la VM de
  l'IUT reste à valider pour la démonstration.
