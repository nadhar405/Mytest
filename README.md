# TP 04 - Installation Jenkins sur Kali/Ubuntu 🚀

Ce repository contient tous les scripts et guides nécessaires pour réaliser le TP 04 sur l'installation et la configuration de Jenkins.

## 📁 Contenu du Repository

```
.
├── README.md                      # Ce fichier
├── GUIDE_COMPLET_JENKINS.md      # Guide détaillé avec toutes les étapes
├── install_jenkins.sh            # Script d'installation automatique de Jenkins
├── install_nginx_proxy.sh        # Script de configuration Nginx comme proxy inverse
├── verify_jenkins.sh             # Script de vérification de l'installation
└── uploads/
    └── TP jenkins.pdf            # Document original du TP
```

## 🎯 Objectifs du TP

- ✅ Installer Jenkins sur Ubuntu 22.04 / Kali Linux
- ✅ Configurer Java 11 comme prérequis
- ✅ Configurer le firewall UFW
- ✅ (Optionnel) Installer Nginx comme proxy inverse
- ✅ Créer un premier projet de build Jenkins

## 🚀 Installation Rapide

### Méthode 1 : Installation Automatique (Recommandée)

```bash
# 1. Cloner le repository
git clone <votre-repo-url> jenkins-tp
cd jenkins-tp

# 2. Rendre les scripts exécutables
chmod +x *.sh

# 3. Installer Jenkins
sudo ./install_jenkins.sh

# 4. (Optionnel) Installer Nginx comme proxy inverse
sudo ./install_nginx_proxy.sh

# 5. Vérifier l'installation
sudo ./verify_jenkins.sh
```

### Méthode 2 : Installation Manuelle

Consultez le [Guide Complet](GUIDE_COMPLET_JENKINS.md) pour les instructions détaillées étape par étape.

## 📋 Prérequis

- **Système** : Ubuntu 22.04 / Kali Linux (à jour)
- **Accès** : Root ou sudo
- **RAM** : Au moins 2 GB
- **Disque** : 10 GB d'espace libre
- **Réseau** : Connexion Internet active

## 🔧 Scripts Disponibles

### 1. `install_jenkins.sh`

Script d'installation automatique qui :
- Met à jour le système
- Installe Java 11
- Installe Jenkins
- Configure le service Jenkins
- Configure le firewall UFW
- Affiche le mot de passe administrateur initial

**Usage :**
```bash
sudo ./install_jenkins.sh
```

### 2. `install_nginx_proxy.sh`

Script de configuration Nginx qui :
- Installe Nginx
- Configure Nginx comme proxy inverse pour Jenkins
- Configure Jenkins pour écouter uniquement sur localhost
- Redémarre les services

**Usage :**
```bash
sudo ./install_nginx_proxy.sh
```

### 3. `verify_jenkins.sh`

Script de vérification qui teste :
- Installation de Java
- Service Jenkins
- Port d'écoute (8080)
- Configuration du firewall
- Nginx (si installé)
- Connectivité HTTP

**Usage :**
```bash
sudo ./verify_jenkins.sh
```

## 🌐 Accès à Jenkins

Après l'installation, accédez à Jenkins via :

- **Accès direct** : `http://localhost:8080` ou `http://VOTRE_IP:8080`
- **Via Nginx** (si configuré) : `http://VOTRE_IP`

### Première connexion

1. Récupérez le mot de passe administrateur initial :
   ```bash
   sudo cat /var/lib/jenkins/secrets/initialAdminPassword
   ```

2. Ouvrez Jenkins dans votre navigateur
3. Entrez le mot de passe
4. Installez les plugins recommandés
5. Créez votre premier utilisateur administrateur

## 📚 Documentation

- **[Guide Complet](GUIDE_COMPLET_JENKINS.md)** : Documentation détaillée avec toutes les étapes, captures d'écran et dépannage
- **[PDF Original](uploads/TP%20jenkins.pdf)** : Document du TP fourni par l'enseignante

## 🐛 Dépannage

### Jenkins ne démarre pas

```bash
# Vérifier les logs
sudo journalctl -u jenkins -n 50

# Vérifier Java
java --version

# Vérifier les permissions
sudo chown -R jenkins:jenkins /var/lib/jenkins
```

### Port 8080 déjà utilisé

```bash
# Identifier le processus
sudo lsof -i :8080

# Changer le port Jenkins
sudo nano /etc/default/jenkins
# Modifier : HTTP_PORT=8081
sudo systemctl restart jenkins
```

### Firewall bloque l'accès

```bash
# Autoriser le port
sudo ufw allow 8080/tcp
sudo ufw reload
```

Pour plus de solutions, consultez la section [Dépannage](GUIDE_COMPLET_JENKINS.md#-dépannage) du guide complet.

## 📝 Commandes Utiles

```bash
# Gestion du service
sudo systemctl start jenkins      # Démarrer
sudo systemctl stop jenkins       # Arrêter
sudo systemctl restart jenkins    # Redémarrer
sudo systemctl status jenkins     # Statut

# Logs
sudo journalctl -u jenkins -f     # Logs en temps réel
sudo tail -f /var/log/jenkins/jenkins.log

# Mot de passe initial
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

## 🎓 Premier Projet Jenkins

Après la configuration initiale, créez votre premier projet :

1. Cliquez sur **New Item**
2. Nom : `first-build`
3. Type : **Freestyle project**
4. Build step : **Execute shell**
5. Commande : `echo "Ceci est une version de test sur Jenkins"`
6. Cliquez sur **Build Now**

Consultez le [Guide Complet](GUIDE_COMPLET_JENKINS.md#-premier-projet-jenkins) pour plus de détails.

## 🔒 Sécurité

⚠️ **Important** :
- Changez le mot de passe administrateur par défaut
- Configurez l'authentification et les autorisations
- Utilisez HTTPS en production (avec Let's Encrypt)
- Mettez à jour Jenkins régulièrement
- Sauvegardez régulièrement `/var/lib/jenkins`

## 📊 Vérification de l'Installation

Exécutez le script de vérification pour un diagnostic complet :

```bash
sudo ./verify_jenkins.sh
```

Le script vérifie :
- ✅ Installation de Java
- ✅ Package Jenkins
- ✅ Service Jenkins (actif et activé)
- ✅ Port d'écoute 8080
- ✅ Configuration du firewall
- ✅ Nginx (si installé)
- ✅ Connectivité HTTP

## 🤝 Contribution

Ce projet a été créé pour le TP 04 du module "Virtualisation et conteneurs" enseigné par Mme Hela OUESLATI.

## 📞 Support

En cas de problème :
1. Consultez la section [Dépannage](GUIDE_COMPLET_JENKINS.md#-dépannage)
2. Vérifiez les logs : `sudo journalctl -u jenkins -f`
3. Exécutez le script de vérification : `sudo ./verify_jenkins.sh`

## 📖 Ressources Supplémentaires

- [Documentation officielle Jenkins](https://www.jenkins.io/doc/)
- [Jenkins Pipeline](https://www.jenkins.io/doc/book/pipeline/)
- [Jenkins Plugins](https://plugins.jenkins.io/)
- [Jenkins Community](https://www.jenkins.io/participate/)

## 📅 Informations du TP

- **Module** : Virtualisation et conteneurs
- **Niveau** : RSI 31
- **Année universitaire** : 2022/2023
- **Enseignante** : Hela OUESLATI

---

**Bon travail ! 🎉**

Si vous avez des questions, consultez le [Guide Complet](GUIDE_COMPLET_JENKINS.md) ou les logs système.
