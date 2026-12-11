# DEBIAN PRESEED



L'automatisation est basé sur Debian 13 AMD64.

IL faudra installer le package suivant pour l'extraction de l'iso ainsi que le build:

```
apt -y install xorriso
```

Ensuite suivre les étapes suivantes :

```
cd /root
wget https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/debian-13.3.0-amd64-netinst.iso
xorriso -osirrox on -indev debian-13.3.0-amd64-netinst.iso -extract / isofiles/
```

Copier le contenu du fichier preseed suivant dans /root/isofiles:

```

# loulax - 2026

# Preseed sample

# Sources:
# https://debian-facile.org/doc:install:preseed
# https://www.debian.org/releases/etch/example-preseed.txt

#### Contents of the preconfiguration file:
### Localization

### Language: full English
d-i debian-installer/locale string en_US.UTF-8
d-i localechooser/supported-locales multiselect en_US.UTF-8

### Keyboard: French AZERTY (reliable)
d-i console-setup/ask_detect boolean false
d-i keyboard-configuration/modelcode string pc105
d-i keyboard-configuration/xkb-keymap select fr
d-i keyboard-configuration/layoutcode string fr
d-i keyboard-configuration/variantcode string
d-i keyboard-configuration/optionscode string
d-i console-keymaps-at/keymap select fr
d-i console-setup/layoutcode string fr

# -------------- USER ------------
# To NOT Create a normal user:
#d-i passwd/make-user boolean false

# To create a normal user account.
d-i passwd/user-fullname string loulax
d-i passwd/username string loulax
# Normal user's password, either in clear text

d-i passwd/user-password password MySup3rP@$$w0rd_Un3ncrypt3d
d-i passwd/user-password-again password MySup3rP@$$w0rd_Un3ncrypt3d

#  ---------------- ROOT User -------------

### ROOT account settings
# Root password, either in clear text
d-i passwd/root-password password MySup3rP@$$w0rd_Un3ncrypt3d
d-i passwd/root-password-again password MySup3rP@$$w0rd_Un3ncrypt3d

### Network configuration
# netcfg will choose an interface that has link if possible. This makes it
# skip displaying a list if there is more than one interface.

# ----------------- NETWORK ------------------

d-i netcfg/choose_interface select auto

# Disable that annoying WEP key dialog.
# d-i netcfg/wireless_wep string
# d-i hw-detect/load_firmware boolean false

# ----------------- HOSTNAME ------------------

d-i netcfg/get_hostname string debian 
d-i netcfg/hostname string debian
d-i netcfg/get_domain string loulax.fr
d-i netcfg/domain string loulax.fr
d-i netcfg/override_dhcp boolean true

# ----------------- MIRROR --------------------

### Mirror settings
# If you select ftp, the mirror/country string does not need to be set.
d-i mirror/protocol string http
d-i mirror/country string manual
d-i mirror/http/hostname string ftp.fr.debian.org
d-i mirror/http/directory string /debian
d-i mirror/http/proxy string
# Suite to install.
d-i mirror/suite string trixie

# ------------ CLOCK -------------
### Clock and time zone setup
# Controls whether or not the hardware clock is set to UTC.
# d-i clock-setup/utc boolean true

# You may set this to any valid setting for $TZ; see the contents of
# /usr/share/zoneinfo/ for valid values.
d-i time/zone string Europe/Paris

# --------------- TARGET Installation Disk ----------------

# Sélection automatique du disque (si un seul disque)
d-i partman-auto/disk string /dev/sda

# Méthode: chiffrement LUKS + LVM
d-i partman-auto/method string crypto

# Utiliser 100% du volume group
d-i partman-auto-lvm/guided_size string max

# Supprimer d'éventuelles configs existantes
d-i partman-lvm/device_remove_lvm boolean true
d-i partman-md/device_remove_md boolean true
d-i partman-crypto/device_remove_crypto boolean true

# Partitionnement automatique : tout dans /
d-i partman-auto/choose_recipe select atomic

# Confirmations (CRITIQUES pour éviter les prompts)
d-i partman-partitioning/confirm_write_new_label boolean true
d-i partman/choose_partition select finish
d-i partman/confirm boolean true
d-i partman/confirm_nooverwrite boolean true

# ?? MANQUANT dans ta config
d-i partman-lvm/confirm boolean true
d-i partman-lvm/confirm_nooverwrite boolean true

# Chiffrement LUKS
d-i partman-crypto/passphrase password MySup3rP@$$w0rd_Un3ncrypt3d
d-i partman-crypto/passphrase-again password MySup3rP@$$w0rd_Un3ncrypt3d

# ----------------- PACKAGE Setup --------------------

### Apt setup
# You can choose to install non-free and contrib software.
d-i apt-setup/non-free boolean true
d-i apt-setup/contrib boolean true
# Uncomment this if you don't want to use a network mirror.
d-i apt-setup/use_mirror boolean true
# Select which update services to use; define the mirrors to be used.
# Values shown below are the normal defaults.
d-i apt-setup/services-select multiselect security, updates
d-i apt-setup/security_host string security.debian.org

# Individual additional packages to install
d-i pkgsel/include string sudo net-tools git curl zsh

# Whether to upgrade packages after debootstrap.
# Allowed values: none, safe-upgrade, full-upgrade
# d-i pkgsel/upgrade select full-upgrade

# Participation to popularity contest
popularity-contest popularity-contest/participate boolean false

# Installations
tasksel tasksel/first multiselect standard, ssh-server

d-i apt-setup/cdrom/set-first boolean false
d-i apt-setup/cdrom/set-next boolean false
d-i apt-setup/cdrom/set-failed boolean false

### GRUB automatic install
d-i grub-installer/only_debian boolean true
d-i grub-installer/with_other_os boolean false
d-i grub-installer/bootdev string default

### Finishing up the installation
d-i finish-install/keep-consoles boolean false
d-i cdrom-detect/eject boolean true
d-i debian-installer/exit/reboot boolean true
d-i finish-install/reboot_in_progress note

# Post-Installation
d-i preseed/late_command string \
    in-target mkdir -p /root/.ssh; \
    in-target bash -c 'printf "%s\n" "ecdsa-sha2-nistp521 AAAAE2VjZHNhLXNoYTItbmlzdHA1MjEAAAAIbmlzdHA1MjEAAACFBADFjZZvzohINpxhN6D+tQoB1Zrw6oFaUh9SCr7W4O8eDElgLkxog9B+pAXURURCIRzTaydVLqG1O7Q8g09bSC4PvAC5zHJHJ+on+IiTp++3SWhS6NS/9KSC6kUD7FZGqJnSH/vjmQs1b8BbP9ASwZTngZ9I+QGvgwSdF2LHkoOWPNmjVA== root@master" > /root/.ssh/authorized_keys'; \
    in-target chmod 600 /root/.ssh/authorized_keys; \
    in-target chmod 700 /root/.ssh
```

Ensuite il faudra modifier la ligne suivante dans ce fichier "isofiles/isolinux/txt.cfg" :

```
append vga=788 initrd=/install.amd/initrd.gz auto=true priority=high preseed/file=/cdrom/preseed.cfg --- quiet
```

Puis également dans "isofiles/isolinux/menu.cfg" (optionnel):

```
menu title Deblx-custom (BIOS mode)
```

Et une fois que tous les paramètres ont bien étaient vérifiés dans le preseed, il suffira de build l'iso avec cette commande :

```
xorriso -as mkisofs \
  -o ../debian-preseed.iso \
  -r -J -joliet-long -l \
  -V "DEBIAN_PRESEED" \
  -isohybrid-gpt-basdat \
  -b isolinux/isolinux.bin \
  -c isolinux/boot.cat \
  -no-emul-boot -boot-load-size 4 -boot-info-table \
  -eltorito-alt-boot \
  -e EFI/boot/bootx64.efi \
  -no-emul-boot \
  .
```

