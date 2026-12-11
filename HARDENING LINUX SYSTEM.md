# HARDENING LINUX SYSTEM



## SSH

Toutes les configuration du ssh se font dans /etc/ssh/sshd_config

- Changer le port ssh d'écoute

  ```
  Port 22 => Port XX
  ```

- Désactiver l'authentification par mot de passe et passer par l'authentification par clé

  ```
  PasswordAuthentication no
  PubkeyAuthentication yes	
  ```

- Si l'utilisateur root est nécessaire privilégier plutôt l'authentification par clé privé 

  ```
  PermitRootLogin without-password
  ```

## PAM

Le module pam est une partie très puissante sur la sécurisation de l'authentification des utilisateurs du système. Il permet de gérer l'accés des utilisateurs, la politique de mot de passe par défaut, les services d'authentification (Radius, LDAP...)

<u>Configuration de la politique de mot de passe par défaut</u>:

Je vais utiliser pour ça le module pam password-quality, il faut d'abord l'installer :

```
apt -y install libpam-pwquality
```

Ensuite editer le fichier /etc/pam.d/common-password, ajouter les lignes suivantes: 

```
password        requisite                       pam_pwquality.so retry=3 enforce_for_root
password        requisite      pam_unix.so obscure use_authtok try_first_pass yescrypt
password        requisite                       pam_passwdqc.so
```

Pam_pwquality.so : **enforce_for_root** permet de forcer lors de la création ou la mise à jour d'un mot de passe la politique définie. Tant que les conditions ne sont pas respectées, aucune modification ne sera appliqué.

pam_pwquality.so

pam_unix.so: 

Pam_passwdqc.so : 

Editer le fichier /etc/security/pwquality.conf et ajuster les paramètres suivants selon la politique souhaité:

```
minlen = 12 #Nombre de caractères minimals dans le mot de passe
minclass = 4 #Nombre de classe souhaitée dans le mot de passe (lower,upper,num,chars)
```

Commenter la ligne suivante pour ne pas permettre la connexion sans mot de passe:

password       required                        pam_permit.so

Limiter le nombre d'accès à root via su aux membres du groupe wheel. Ajouter la ligne suivante dans /etc/pam.d/su et /etc/pam.d/su-l

```
auth    required pam_wheel.so use_uid root_only
```



## Permissions FileSystem

Set chmod 600 to user root to these files and directories  :

```
File: /boot/grub/grub.cfg                                 [ OK ]
File: /etc/crontab                                        [ OK ]
File: /etc/group                                          [ OK ]
File: /etc/group-                                         [ OK ]
File: /etc/hosts.allow                                    [ OK ]
File: /etc/hosts.deny                                     [ OK ]
File: /etc/issue                                          [ OK ]
File: /etc/issue.net                                      [ OK ]
File: /etc/motd                                           [ OK ]
File: /etc/passwd                                         [ OK ]
File: /etc/passwd-                                        [ OK ]
File: /etc/ssh/sshd_config                                [ OK ]
Directory: /root/.ssh                                     [ OK ]
Directory: /etc/cron.d                                    [ OK ]
Directory: /etc/cron.daily                                [ OK ]
Directory: /etc/cron.hourly                               [ OK ]
Directory: /etc/cron.weekly                               [ OK ]
Directory: /etc/cron.monthly															[ OK ]
```

## DNS

Use min 2 nameservers in /etc/resolv.conf

## SYSTEM HARDENING

- Disable core dump to prevent buffer overflow. Edit file /etc/security/limits.conf and add the following parameters

  ```
  * hard core 0
  * soft core 0
  ```

  Next add these parameters in /etc/sysctl.conf

  ```
  fs.suid_dumpable = 0
  kernel.core_pattern = |/bin/false
  dev.tty.ldisc_autoload = 0
  kernel.core_uses_pid = 0
  fs.protected_fifos = 2
  kernel.core_uses_pid = 1
  kernel.kptr_restrict = 2
  kernel.modules_disabled = 1 #### Attention car ce paramètre peux avoir une incidence au reboot
  kernel.sysrq = 0
  kernel.unprivileged_bpf_disabled = 1
  kernel.yama.ptrace_scope = 1 2 3
  net.core.bpf_jit_harden = 2
  net.ipv4.conf.all.accept_redirects = 0
  net.ipv4.conf.all.log_martians = 1
  net.ipv4.conf.default.log_martians = 1
  net.ipv4.conf.all.rp_filter = 1
  net.ipv4.conf.all.send_redirects = 0
  net.ipv4.conf.default.accept_redirects = 0
  net.ipv4.conf.default.accept_source_route = 0
  net.ipv6.conf.all.accept_redirects = 0
  net.ipv6.conf.all.accept_source_route = 0
  net.ipv6.conf.default.accept_redirects = 0
  ```

  Activates the changes by this commands:

  ```
  sysctl -p /etc/sysctl.conf
  ```



## Apache2

Installer les modules suivants pour la sécurité d'apache2 et l'antiddos

```
apt -y install libapache2-mod-security2 libapache2-mod-evasive
```

