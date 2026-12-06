# Image de base des 4 conteneurs : Ubuntu + sshd + Python.
# Tout le reste est installé par Ansible.
FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Europe/Paris

RUN apt-get update \
 && apt-get install -y --no-install-recommends openssh-server python3 python3-apt tzdata \
 && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 22
ENTRYPOINT ["/entrypoint.sh"]
