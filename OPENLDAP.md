# OPENLDAP

## Préconfiguration

```
sudo apt update & sudo apt upgrade
hostnamectl set-hostname loulax.local
sudo nano /etc/hosts
```

## Installation

```
sudo apt install apache2 php php-cgi libapache2-mod-php php-mbstring php-common php-pear slapd ldap-utils -y
```

Lorsque les paquets slapd et ldap-utils seront installés, il sera demandé le mot de passe de l'administrateur de l'annuaire ldap.

Ensuite pour voir l'annuaire actuellement créé voici la commande :

```
sudo slapcat
```

Activer la configuration php-cgi:

```
a2enconf php*-cgi
systemctl reload apache2
```

Puis activer apache2 au démarrage

```
systemctl enable apache2
```

## Configuration

Ensuite rendez-vous sur le navigateur à l'adresse de votre machine, pour ma part http://192.168.11.132/lam/templates/login.php. Rendez-vous sur  "LAM configuration" > "Edit server profiles". Les identifiants sont "lam":"lam".

Il faudra ici renseigner les informations d'annuaire tel que le suffix, le DN etc, partout où il y aura mondomain.org il faudra remplacer par le fqdn configuré au préalable sur la machine.

Configurez ensuite le mot de passe de l'utilisateur LAM ainsi que les informations de fuseau horaire. Une fois que c'est bien configuré, descendre tout en bas puis sauvegardez.

Se rendre ensuite dans l'onglet "Types de compte" et renseigner également les informations demandées puis enregistrer. Une déconnexion automatique sera faite et il faudra se reconnecter avec les informations d'authentification de l'admin du domaine. Un message indiquera que les suffixes sont manquants dans la base, il sera alors proposé de les créer automatiquement.

Dès lors l'annuaire sera fonctionnel, il faudra désormais créer les différents objets nécessaires son organisation.

Si l'on va dans "Tools" > "Tree view", on y retrouvera actuellement l'organisation de la forêt qui est très simpliste.