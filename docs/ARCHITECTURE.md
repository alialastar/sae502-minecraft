# Architecture et choix techniques

## Schéma

    Joueurs --HTTP 80 (publié 8080)--> ct-web (Apache)
    Joueurs --25565------------------> ct-mc  (Java + server.jar)

    ct-manager (Ansible) --SSH 22--> ct-web, ct-mc, ct-backup
    ct-mc --rsync/SSH (clé dédiée)--> ct-backup
    ct-web <--date de dernière sauvegarde-- ct-backup (lue par le rôle portail)

## Dépendances entre rôles

- common : en premier, sur toutes les machines (paquets, sshd).
- minecraft : avant backup (le script a besoin de RCON et du monde).
- backup : avant portail (le portail affiche la date de la dernière archive).
- Si ct-backup est indisponible : la sauvegarde échoue sans casser le serveur
  de jeu ; le portail affiche "aucune sauvegarde".

## Choix techniques

- Un rôle par fonction : on peut redéployer ou modifier une partie sans toucher aux autres.
- Jar Minecraft : téléchargé depuis la fiche officielle Mojang de la version
  choisie, avec contrôle de l'empreinte SHA1 publiée par Mojang.
- RCON : activé sur le port 25575 (non publié), mot de passe dans Ansible Vault,
  client Python minimal `mc-rcon`. Sert à figer le monde pendant la sauvegarde.
- Pas de systemd dans les conteneurs : Java est lancé avec `start-stop-daemon`,
  sshd est le processus principal du conteneur.
- server.properties : Minecraft le réécrit à chaque démarrage. Ansible
  compare donc le modèle (`server.properties.ansible`), le copie et redémarre
  le serveur seulement si le modèle change. Cela garde `site.yml` idempotent.
- Idempotence : relancer `site.yml` donne `changed=0` quand rien n'a changé.
