# SELINUX



SELINUX est une extension de sécurité intégré dans le noyau linux. Celui-ci a été développé par la NSA afin de pousser le contrôle de la sécurité du système, il s'appuie sur un modèle de contrôle plus strict (MAC: Mandatory Access Control). A contratrio du modèle classique (DAC: Discretionary Access Control) qui gère les permissions standards à savoir celle couramment utilisé pour la gestion des droits sur les fichiers/répertoires "RWX", le modèle MAC va ajouter une étiquette sur le processus / fichier. Même si un utilisateur standard a des droits sur un fichier/processus, grâce à un contexte de sécurité précis, selinux sera capable de les lui "retirer".

Par exemple sur un serveur web avec une base de donnée, celle-ci sera en mesure d'écrire dans les répertoires nécessaires mais en aucun cas exécuter des binaires, ce qui peut être très pratique si la base de donnée est compromise.

## Installation

Sur Debian, par défaut selinux n'est pas installé. Il faudra alors installer les paquets suivants :

```
$ apt -y install selinux-utils policycoreutils-python-uti selinux-basics selinux-policy-default auditd
```

Pour vérifier l'état d'SELinux :

```
$ sestatus
SELinux status:                 disabled
```



## Les modes d'SELinux

- Enforcing (mode strict): Dans ce mode, selinux applique toutes les règles définies par ses politiques. Chaque action réalisé par un processus est vérifiée. Si une règle est violée, l'action est bloqué et est consignée dans les logs.

  <u>Commandes utiles:</u>

  Cette commande permet d'afficher le mode actuel

  ```sh
  $ getenforce
  Enforcing
  ```

  Pour passer en mode enforcing temporairement jusqu'au prochain redémarrage :

  ```sh
  $ setenforce 1
  ```

- Permissive: Le mode permissive est un mode d'observation. Ce mode permet quand même à selinux de remonter les violations sans bloquer les actions.

  Pour activer temporairement le mode permissive:

  ```sh
  $ setenforce 0
  ```

- Disabled: Ce mode désactive complètement SELinux y compris la journalisation.

Pour définir de façon permanente un mode, il faudra éditer le fichier suivant :

```
/etc/selinux/config
```

Exemple de configuration:

```
SELINUX     = enforcing
SELINUXTYPE = targeted
```



## Les étiquettes de sécurité

Les étiquettes sont appliquées à chaque processus, fichier, répertoire, port réseau et permet au système de savoir qui a le droit de faire quoi.

Une étiquette est structuré de la manière suivante:

```
utilisateur: rôle: type: niveau
```

Pour un fichier par exemple:

```
unconfined_u: object_r: httpd_sys_content_t: s0
```

- **unconfined_u** : l’utilisateur SELinux (pas forcément lié à l’utilisateur Unix).
- **object_r** : le rôle, souvent `object_r` pour les fichiers.
- **httpd_sys_content_t**: le **type**, la partie la plus importante, qui définit les règles d’accès.
- **s0**: le niveau (utilisé pour les politiques MLS, moins fréquent).

Pour afficher l'étiquette associée à un fichier :

```sh
ls -Z /path/file
```

Pour afficher l'étiquette associée à un processus:

```sh
ps -eZ | grep nginx
```

### Modifier une étiquette

```sh
chcon -t httpd_sys_content_t mon_fichier
```

### Restaurer une étiquette (selon la politique)

```sh
restorecon -v /var/www/html/mon_fichier
```



### Exemple d'utilisation

Imaginons que vous placez une page web dans `/opt/mon_site`. Par défaut, ce répertoire aura un type incompatible (`default_t`), et Apache ne pourra pas y accéder, même avec les bonnes permissions Unix. Il faudra:

```sh
semanage fcontext -a -t httpd_sys_content_t "/opt/mon_site(/.*)?"
restorecon -R /opt/mon_site
```



## Types de politiques

Il existe deux grands types de politiques:

- **targeted** (ciblée) : seules certaines applications critiques (comme Apache, PostgreSQL, SSH) sont confinées.
- **MLS** (Multi-Level Security): utilisée dans des environnements à très haute sécurité, elle introduit des niveaux et catégories plus complexes.

Par défaut sur la majorité des systèmes c'est la politique "**Targeted**" qui est active.

## Outils essentiels

<u>Vérifier les politiques mise en place pour lister les ports, fichiers et paramètres connus de SELinux:</u>

- semanage port -l
- semanage fcontext -l
- semanage boolean -l



