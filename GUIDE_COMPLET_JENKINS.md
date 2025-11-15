# TP 04 - Guide Complet d'Installation Jenkins sur Kali/Ubuntu

## 📋 Table des Matières
1. [Introduction](#introduction)
2. [Prérequis](#prérequis)
3. [Installation Automatique](#installation-automatique)
4. [Installation Manuelle](#installation-manuelle)
5. [Configuration Nginx](#configuration-nginx)
6. [Premier Projet Jenkins](#premier-projet-jenkins)
7. [Dépannage](#dépannage)

---

## 🎯 Introduction

Jenkins est un serveur d'automatisation open-source utilisé pour gérer efficacement les tâches de construction et de déploiement de logiciels.

### Objectifs du TP
- ✅ Installer Jenkins sur Ubuntu 22.04 / Kali Linux
- ✅ Configurer le firewall UFW
- ✅ Installer Nginx comme proxy inverse (optionnel)
- ✅ Créer un premier projet de build Jenkins

---

## 🔧 Prérequis

### Système requis
- Ubuntu 22.04 / Kali Linux (à jour)
- Accès root ou sudo
- Connexion Internet
- Au moins 2 GB de RAM
- 10 GB d'espace disque libre

### Ports utilisés
- **8080** : Jenkins (accès direct)
- **80** : Nginx (proxy inverse, optionnel)
- **50022** : SSH Jenkins (optionnel)

---

## 🚀 Installation Automatique

### Méthode Rapide (Recommandée)

```bash
# 1. Télécharger les scripts
cd ~
git clone <votre-repo> jenkins-tp
cd jenkins-tp

# 2. Rendre les scripts exécutables
chmod +x install_jenkins.sh
chmod +x install_nginx_proxy.sh
chmod +x verify_jenkins.sh

# 3. Exécuter l'installation
sudo ./install_jenkins.sh

# 4. (Optionnel) Installer Nginx comme proxy inverse
sudo ./install_nginx_proxy.sh

# 5. Vérifier l'installation
sudo ./verify_jenkins.sh
```

---

## 📝 Installation Manuelle

### Étape 1 : Mise à jour du système

```bash
# Mettre à jour tous les packages
sudo apt update -y
sudo apt upgrade -y

# Installer les dépendances
sudo apt install -y wget gnupg2 software-properties-common \
                    apt-transport-https ca-certificates curl
```

### Étape 2 : Installation de Java

Jenkins nécessite Java pour fonctionner.

```bash
# Installer Java 11
sudo apt install openjdk-11-jdk-headless -y

# Vérifier l'installation
java --version
```

**Résultat attendu :**
```
openjdk 11.0.x 2023-xx-xx
OpenJDK Runtime Environment (build 11.0.x+x-Ubuntu-xxx)
OpenJDK 64-Bit Server VM (build 11.0.x+x-Ubuntu-xxx, mixed mode)
```

### Étape 3 : Installation de Jenkins

```bash
# Télécharger la clé GPG Jenkins
wget -q -O - https://pkg.jenkins.io/debian-stable/jenkins.io.key | \
  gpg --dearmor -o /usr/share/keyrings/jenkins.gpg

# Ajouter le repository Jenkins
sh -c 'echo deb [signed-by=/usr/share/keyrings/jenkins.gpg] \
  http://pkg.jenkins.io/debian-stable binary/ > \
  /etc/apt/sources.list.d/jenkins.list'

# Mettre à jour le cache APT
sudo apt update -y

# Installer Jenkins
sudo apt install jenkins -y
```

### Étape 4 : Gestion du service Jenkins

```bash
# Démarrer Jenkins
sudo systemctl start jenkins

# Activer Jenkins au démarrage
sudo systemctl enable jenkins

# Vérifier le statut
sudo systemctl status jenkins
```

**Résultat attendu :**
```
● jenkins.service - Jenkins Continuous Integration Server
   Loaded: loaded (/lib/systemd/system/jenkins.service; enabled)
   Active: active (running) since ...
```

### Étape 5 : Configuration du Firewall

```bash
# Installer UFW si nécessaire
sudo apt install ufw -y

# Autoriser les ports nécessaires
sudo ufw allow 8080/tcp
sudo ufw allow 80/tcp
sudo ufw allow 22/tcp

# Activer le firewall
sudo ufw enable

# Vérifier le statut
sudo ufw status
```

**Résultat attendu :**
```
Status: active

To                         Action      From
--                         ------      ----
8080/tcp                   ALLOW       Anywhere
80/tcp                     ALLOW       Anywhere
22/tcp                     ALLOW       Anywhere
```

### Étape 6 : Vérification de l'installation

```bash
# Vérifier que Jenkins écoute sur le port 8080
ss -antpl | grep 8080
```

**Résultat attendu :**
```
LISTEN 0 50 *:8080 *:* users:(("java",pid=xxxxx,fd=8))
```

### Étape 7 : Récupération du mot de passe initial

```bash
# Afficher le mot de passe administrateur
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

**Exemple de résultat :**
```
9c920e0bc9524362878c5b457a19c9e6
```

⚠️ **Important** : Copiez ce mot de passe, vous en aurez besoin pour la configuration initiale.

---

## 🌐 Configuration Nginx (Optionnel)

### Installation et configuration

```bash
# Installer Nginx
sudo apt install nginx -y

# Créer le fichier de configuration
sudo nano /etc/nginx/conf.d/jenkins.conf
```

**Contenu du fichier :**
```nginx
server {
    listen 80;
    
    server_name jenkins.example.com;  # Remplacez par votre domaine ou IP
    
    location / {
        proxy_set_header Host $host:$server_port;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_pass http://127.0.0.1:8080;
        proxy_read_timeout 90;
        proxy_http_version 1.1;
        proxy_request_buffering off;
        add_header 'X-SSH-Endpoint' 'jenkins.example.com:50022' always;
    }
}
```

### Vérification et activation

```bash
# Vérifier la configuration
sudo nginx -t

# Redémarrer Nginx
sudo systemctl restart nginx
sudo systemctl enable nginx
```

### Configuration de Jenkins pour localhost uniquement

```bash
# Éditer la configuration Jenkins
sudo nano /etc/default/jenkins
```

**Modifier la ligne JENKINS_ARGS :**
```bash
JENKINS_ARGS="--webroot=/var/cache/$NAME/war --httpPort=$HTTP_PORT --httpListenAddress=127.0.0.1"
```

```bash
# Redémarrer Jenkins
sudo systemctl restart jenkins
```

---

## 🎨 Configuration Initiale de Jenkins

### 1. Accès à l'interface Web

Ouvrez votre navigateur et accédez à :
- **Accès direct** : `http://localhost:8080` ou `http://VOTRE_IP:8080`
- **Via Nginx** : `http://VOTRE_DOMAINE` ou `http://VOTRE_IP`

### 2. Déverrouillage de Jenkins

![Unlock Jenkins](https://www.jenkins.io/doc/book/resources/tutorials/setup-jenkins-01-unlock-jenkins-page.jpg)

- Entrez le mot de passe récupéré précédemment
- Cliquez sur **Continue**

### 3. Installation des plugins

![Customize Jenkins](https://www.jenkins.io/doc/book/resources/tutorials/setup-jenkins-02-customize-jenkins-page.jpg)

- Sélectionnez **Install suggested plugins** (recommandé)
- Attendez la fin de l'installation

### 4. Création du premier utilisateur administrateur

![Create Admin User](https://www.jenkins.io/doc/book/resources/tutorials/setup-jenkins-03-create-admin-user-page.jpg)

Remplissez les informations :
- **Username** : votre nom d'utilisateur
- **Password** : votre mot de passe
- **Confirm password** : confirmation
- **Full name** : votre nom complet
- **E-mail address** : votre email

Cliquez sur **Save and Continue**

### 5. Configuration de l'URL Jenkins

![Instance Configuration](https://www.jenkins.io/doc/book/resources/tutorials/setup-jenkins-04-instance-configuration-page.jpg)

- Vérifiez l'URL (généralement pré-remplie)
- Cliquez sur **Save and Finish**

### 6. Jenkins est prêt !

![Jenkins Ready](https://www.jenkins.io/doc/book/resources/tutorials/setup-jenkins-05-jenkins-ready-page.jpg)

Cliquez sur **Start using Jenkins**

---

## 🏗️ Premier Projet Jenkins

### Création d'un projet "Freestyle"

#### 1. Créer un nouveau projet

- Cliquez sur **New Item** dans le menu de gauche
- Entrez le nom : `first-build`
- Sélectionnez **Freestyle project**
- Cliquez sur **OK**

#### 2. Configuration du projet

**Section General :**
- **Description** : `Ceci est une version de test sur Jenkins`

**Section Build :**
- Cliquez sur **Add build step**
- Sélectionnez **Execute shell**
- Entrez la commande :
  ```bash
  echo "Ceci est une version de test sur Jenkins"
  ```

#### 3. Sauvegarder et exécuter

- Cliquez sur **Save**
- Sur la page du projet, cliquez sur **Build Now**

#### 4. Vérifier les résultats

- Dans **Build History**, cliquez sur le numéro du build (ex: #1)
- Cliquez sur **Console Output**
- Vous devriez voir :
  ```
  Started by user admin
  Running as SYSTEM
  Building in workspace /var/lib/jenkins/workspace/first-build
  [first-build] $ /bin/sh -xe /tmp/jenkins...sh
  + echo Ceci est une version de test sur Jenkins
  Ceci est une version de test sur Jenkins
  Finished: SUCCESS
  ```

---

## 🔍 Vérification et Tests

### Script de vérification automatique

```bash
# Exécuter le script de vérification
sudo ./verify_jenkins.sh
```

### Vérifications manuelles

```bash
# 1. Vérifier le service Jenkins
sudo systemctl status jenkins

# 2. Vérifier le port d'écoute
ss -antpl | grep 8080

# 3. Vérifier les logs Jenkins
sudo tail -f /var/log/jenkins/jenkins.log

# 4. Vérifier l'espace disque
df -h /var/lib/jenkins

# 5. Vérifier la version Jenkins
java -jar /usr/share/java/jenkins.war --version
```

---

## 🐛 Dépannage

### Problème : Jenkins ne démarre pas

```bash
# Vérifier les logs
sudo journalctl -u jenkins -n 50

# Vérifier si Java est installé
java --version

# Vérifier les permissions
sudo chown -R jenkins:jenkins /var/lib/jenkins
sudo chown -R jenkins:jenkins /var/cache/jenkins
sudo chown -R jenkins:jenkins /var/log/jenkins
```

### Problème : Port 8080 déjà utilisé

```bash
# Identifier le processus utilisant le port
sudo lsof -i :8080

# Changer le port Jenkins
sudo nano /etc/default/jenkins
# Modifier : HTTP_PORT=8081

# Redémarrer Jenkins
sudo systemctl restart jenkins
```

### Problème : Mot de passe initial introuvable

```bash
# Réinitialiser le mot de passe
sudo systemctl stop jenkins
sudo rm /var/lib/jenkins/secrets/initialAdminPassword
sudo systemctl start jenkins

# Attendre 30 secondes puis récupérer le nouveau mot de passe
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

### Problème : Nginx ne peut pas se connecter à Jenkins

```bash
# Vérifier que Jenkins écoute sur localhost:8080
ss -antpl | grep 8080

# Vérifier les logs Nginx
sudo tail -f /var/log/nginx/error.log

# Tester la connexion
curl http://127.0.0.1:8080
```

### Problème : Firewall bloque l'accès

```bash
# Vérifier le statut UFW
sudo ufw status verbose

# Réautoriser les ports
sudo ufw allow 8080/tcp
sudo ufw allow 80/tcp

# Recharger UFW
sudo ufw reload
```

---

## 📚 Commandes Utiles

### Gestion du service Jenkins

```bash
# Démarrer
sudo systemctl start jenkins

# Arrêter
sudo systemctl stop jenkins

# Redémarrer
sudo systemctl restart jenkins

# Recharger la configuration
sudo systemctl reload jenkins

# Statut
sudo systemctl status jenkins

# Activer au démarrage
sudo systemctl enable jenkins

# Désactiver au démarrage
sudo systemctl disable jenkins
```

### Logs Jenkins

```bash
# Logs système
sudo journalctl -u jenkins -f

# Logs Jenkins
sudo tail -f /var/log/jenkins/jenkins.log

# Logs d'accès
sudo tail -f /var/log/jenkins/access.log
```

### Sauvegarde Jenkins

```bash
# Sauvegarder la configuration
sudo tar -czf jenkins-backup-$(date +%Y%m%d).tar.gz /var/lib/jenkins/

# Restaurer
sudo systemctl stop jenkins
sudo tar -xzf jenkins-backup-YYYYMMDD.tar.gz -C /
sudo chown -R jenkins:jenkins /var/lib/jenkins
sudo systemctl start jenkins
```

---

## 🎓 Conclusion

Vous avez maintenant :
- ✅ Installé Jenkins sur Kali/Ubuntu
- ✅ Configuré le firewall
- ✅ (Optionnel) Configuré Nginx comme proxy inverse
- ✅ Créé votre premier projet Jenkins

### Prochaines étapes

1. **Explorer les plugins Jenkins** : Gérer les plugins via "Manage Jenkins" > "Manage Plugins"
2. **Créer des pipelines** : Utiliser Jenkins Pipeline pour des workflows plus complexes
3. **Intégrer Git** : Connecter Jenkins à vos repositories Git
4. **Configurer des webhooks** : Automatiser les builds lors des commits
5. **Ajouter des agents** : Distribuer les builds sur plusieurs machines

### Ressources supplémentaires

- [Documentation officielle Jenkins](https://www.jenkins.io/doc/)
- [Jenkins Pipeline](https://www.jenkins.io/doc/book/pipeline/)
- [Jenkins Plugins](https://plugins.jenkins.io/)
- [Jenkins Community](https://www.jenkins.io/participate/)

---

**Bon travail ! 🎉**
