#!/bin/bash 
set -euo pipefail

RESET="\033[0m"   # reset
BLACK="\033[30m"  # noir
RED="\033[31m"  # rouge
GREEN="\033[32m"  # vert
YELLOW="\033[33m"  # jaune
BLUE="\033[34m" # bleu
PURPLE="\033[35m"  # magenta
CYAN="\033[36m"  # cyan
WHITE="\033[37m"  # blanc


if ! dpkg -s curl &>/dev/null && dpkg -s awscli && dpkg -s unzip &>/dev/null; then

  echo -e "${YELLOW}[+] Installing packages (curl, awscli, unzip)${RESET}" 

fi

apt update &>/dev/null
apt -y install curl awscli &>/dev/null

FLAG_FILE="/var/lib/init_hostname_done"
DOMAIN="loulax.fr"
SUB="mx1"
LATEST_TAG=$(curl -fs https://github.com/iredmail/iRedMail/tags | grep -oP 'refs/tags/\K[0-9]+\.[0-9]+\.[0-9]+' | sort -V | tail -n1)
TODAY=$(date +"%Y-%m-%d")
ENDPOINT_S3="https://s3.gra.io.cloud.ovh.net/"

echo -e "${GREEN}
==================================================
   SETUP IREDMAIL v${LATEST_TAG}
   Author : Loulax
   Host: $(hostname) | Date: $(date)
==================================================
${RESET}"

# Phase 1 : configuration hostname (une seule fois)
if [ ! -f "$FLAG_FILE" ]; then
  echo "➡ Configuring dns (mx1.loulax.fr)..."

  cat > /etc/hosts <<EOF
127.0.0.1 ${SUB}.${DOMAIN} ${SUB} localhost
127.0.1.1 ${SUB}

::1     localhost ip6-localhost ip6-loopback
ff02::1 ip6-allnodes
ff02::2 ip6-allrouters
EOF

  hostnamectl set-hostname "$SUB"

  touch "$FLAG_FILE"

  for i in {10..1}; do
    echo -ne "Restarting in $i seconds...\r"
    sleep 1
  done
  echo

  reboot
  exit 0
fi

# Phase 2 : suite du script après reboot
echo -e "${GREEN}[!] ➡ Hostname and dns already configured, continue...${RESET}"


if [ ! -d "/root/.aws" ]; then

  read -rsp "AWS Access key: " AWS_ACCESS_KEY
  echo
  read -rsp "AWS Secret Key: " AWS_SECRET_KEY
  echo

  echo -e "${YELLOW}[+]Configuring AWS Object Storage to retrieve backup${RESET}"
  mkdir /root/.aws && chmod 700 /root/.aws
  cat > /root/.aws/config <<EOF
  [default]
  region = gra
  output = json
EOF

  cat > /root/.aws/credentials <<EOF
  [default]
  aws_access_key_id = $AWS_ACCESS_KEY
  aws_secret_access_key = $AWS_SECRET_KEY

EOF

  chown -R root:root /root/.aws
  chmod 600 /root/.aws/*

else 

echo -e "${GREEN}[!]AWS API already configured${RESET}"

fi

if [ ! -f /root/$LATEST_TAG.tar.gz ]; then

  echo -e "${YELLOW}[+]Fetching iredmail latest stable release ${RESET}"
  wget https://github.com/iredmail/iRedMail/archive/refs/tags/$LATEST_TAG.tar.gz &>/dev/null

fi

if [ ! -d /root/iRedMail-$LATEST_TAG ]; then

  tar zxvf $LATEST_TAG.tar.gz &>/dev/null

fi


cd /root/iRedMail-$LATEST_TAG
if [ ! -f "/root/iRedMail-$LATEST_TAG/config" ]; then
  aws s3 cp s3://backup-$DOMAIN/config . --endpoint-url="$ENDPOINT_S3"
fi
if [ ! -f "/root/iRedMail-$LATEST_TAG/$DOMAIN.pem" ]; then
  aws s3 cp s3://backup-$DOMAIN/$DOMAIN.pem . --endpoint-url="$ENDPOINT_S3"
fi
if [ ! -f  "/root/iRedMail-$LATEST_TAG/mails-$DOMAIN-$TODAY.zip" ]; then
  aws s3 cp s3://backup-$DOMAIN/mails-$DOMAIN-2026-01-16.zip mails-$DOMAIN-$TODAY.zip --endpoint-url="$ENDPOINT_S3"
fi
if [ ! -f "/root/iRedMail-$LATEST_TAG/backup-mysql-$TODAY.zip" ]; then
  aws s3 cp s3://backup-$DOMAIN/backup-mysql-2026-01-16.zip backup-mysql-$TODAY.zip --endpoint-url="$ENDPOINT_S3"
fi
echo -e "${YELLOW}[+]Installation of iredmail...${RESET}"
chmod +x /root/iRedMail-$LATEST_TAG/iRedMail.sh

if [ ! -d /var/vmail/vmail1 ]; then
  ./iRedMail.sh
else
  echo -e "${GREEN}[+] Iredmail seems to be already installed ${RESET}"
fi

if [ ! -d /var/vmail/vmail1/m/g/m ]; then

  echo -e "${YELLOW}[+] Restoring backup... ${RESET}"
  unzip /root/iRedMail-$LATEST_TAG/mails-$DOMAIN-$TODAY.zip
  unzip /root/iRedMail-$LATEST_TAG/backup-mysql-$DOMAIN-$TODAY.zip
  cp /root/iRedMail-$LATEST_TAG/var/vmail/vmail1 /var/vmail
  cp /root/iRedMail-$LATEST_TAG/var/vmail/backup /var/vmail
  chmod -R 700 /var/vmail/vmail1
  chown -R vmail:vmail /var/vmail/vmail1
  chmod -R 755 /var/vmail/backup
  chown -R root: /var/vmail/backup
  cd /var/vmail/backup/mysql/$(date +%Y)/$(date +%m)/16/
  echo -e "${YELLOW}[+] Restoring mysql database ${RESET}"
  bzip2 -d mysql-2026-01-16-03-30-01.sql.bz2
  mysql -u root -p mysql < mysql-2026-01-16-03-30-01.sql
  echo -e "${YELLOW}[+] Restoring sogo database ${RESET}"
  bzip2 -d sogo-2026-01-16-03-30-01.sql.bz2
  mysql -u root -p sogo < sogo-2026-01-16-03-30-01.sql
  echo -e "${YELLOW}[+] Restoring vmail database ${RESET}"
  bzip2 -d vmail-2026-01-16-03-30-01.sql.bz2
  mysql -u root -p vmail < vmail-2026-01-16-03-30-01.sql
  echo -e "${YELLOW}[+] Restoring iredadmin database...${RESET}"
  bzip2 -d iredadmin-2026-01-16-03-30-01.sql.bz2
  mysql -u root -p iredadmin < iredadmin-2026-01-16-03-30-01.sql

fi