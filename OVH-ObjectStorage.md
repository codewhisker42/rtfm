# OVH Object Storage

OVH comme beaucoup de fournisseurs clouds propose une solution de stockage via ce qu'on appel l'object storage.

Pour pouvoir bénéficier de cette solution idéale par exemple pour faire des backups de son serveur il faudra d'abord créer un projet cloud et ensuite créer un "conteneur d'objets".

La solution d'object storage passe la grande majorité du temps par le système S3 d'AWS donc il faudra installer les outils d'as en ligne de commande pour pouvoir interagir avec l'API.

## Installation

Il faudra installer l'agent sur le serveur depuis lequel faire les backups qui permettra de se connecter à l'instance object storage vers laquelle faire les backups.

### MacOS

```
brew install awscli
```

### Debian / Ubuntu

```
apt -y install awscli
```

Il faudra ensuite configurer l'outil par la commande suivante :

Bien fournir la clé d'accès, la clé secrète le diminutif de la région où est hébergé le container object storage et enfin le format à utiliser pour l'envoi des données à savoir ici du json

```
aws configure
```

Normalement cela va créer un dossier à la racine du home ~/.aws/.

Il faudra modifier les fichiers config et credential pour adapter les informations fournises telles que le endpoint et les clés d'accès.

Config :

```
[default]
region = sbg
endpoint_url = https://s3.sbg.io.cloud.ovh.net/
output = json
```

credential :

```
[default]
aws_secret_access_key = xxxx
aws_access_key_id = xxxx
```

A noter que dans une mise à jour récente de l'api AWS il y a quelques soucis avec la commande aws s3 sur macOS pour le transfert de données.
Afin de pâlier à ça il faudra ajouter ces variables d'environnements :

```
export AWS_REQUEST_CHECKSUM_CALCULATION=when_required
export AWS_RESPONSE_CHECKSUM_VALIDATION=when_required
```

Cette solution par contre désactive la vérification du checksum. Ne pas reproduire sur un environnement Debian ou Ubuntu, pas de problème remarqué dessus.

## Usage

### <u>Copier un fichier</u>

```
aws s3 cp monfichier.txt s3://bucket-name/ --endpoint-url=
```

Parfois il récupère automatiquement le endpoint par défaut d'aws, il faudra dans ce cas spécifier à la fin de la commande --endpoint avec l'url de point de terminaison fourni. Cela doit être le même que celui précisé dans le fichier config.

### <u>Copier un dossier</u>

```
aws s3 sync mon_dossier s3://bucket-name/ --endpoint-url=
```

Attention car car la "synchronisation" d'un dossier va envoyer tous son contenu en brute dans le bucket, la solution pour palier à ça est de créer un fichier compressé pour pas avoir pleins de fichiers dans tous les sens.

### <u>Lister le bucket</u>

```
aws s3 ls s3://bucket-name --endpoint-url=
```

### <u>Suppression d'un fichier dans le bucket</u>

```
aws s3 rm s3://bucket-name/fichier --endpoint-url=
```

### <u>Suppression de la totalité du bucket</u>

```
aws s3 rm --recursive s3://bucket-name/
```

