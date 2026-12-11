# GitLab

Recommandations matérielle par gitlab : 4Go de ram, 40Go de stockage et 4 coeurs dédiés.

La documentation qui va suivre se repose sur une installation d'une vm avec 8Go de ram et un processeur Intel core xeon avec 4 coeurs dédiés ainsi que 60Go de stockage

## Installation

<u>**Prérequis:**</u> Avoir un accès ssh sur le serveur sur lequel installer Gitlab et avoir les droits sudo pour pouvoir installer les différents outils.

```
apt -y install sudo curl perl postfix ca-certificates
sudo EXTERNAL_URL="https://gitlab.example.com" apt-get install gitlab-ee
```

Bien faire attention ici à mettre la bonne url dans EXTERNAL_URL.

Le script va créer un compte root dont le mot de passe sera disponible pendant 24h dans /etc/gitlab/initial_root_password. Il est donc fortement recommandé de changer le mot de passe à la 1ère connexion pour éviter de se retrouver bloquer par la suite.

## Configuration

Pour permettre aux clients de pouvoir utiliser git, il modifier le fichier de configuration dans /etc/gitlab/gitlab.rb pour activer la connexion ssh.

Ouvrir le fichier avec un editeur comme vim ou nano et modifier les lignes suivantes :

```
gitlab_sshd["enable"] = true
gitlab_sshd["listen_address"] = "<ip-local>:<port>"
```

