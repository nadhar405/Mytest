#!/bin/bash

# Script d'installation automatique de Jenkins sur Ubuntu/Kali
# TP 04 - Mise en place Jenkins
# Auteur: Assistant Blackbox
# Date: 15 Novembre 2025

set -e

echo "=========================================="
echo "Installation de Jenkins sur Ubuntu/Kali"
echo "=========================================="
echo ""

# Vérifier si l'utilisateur est root
if [ "$EUID" -ne 0 ]; then 
    echo "⚠️  Ce script doit être exécuté en tant que root (sudo)"
    exit 1
fi

# Étape 1: Mise à jour du système
echo "📦 Étape 1: Mise à jour du système..."
apt update -y
apt upgrade -y

# Installation des dépendances
echo "📦 Installation des dépendances..."
apt install -y wget gnupg2 software-properties-common apt-transport-https ca-certificates curl

# Étape 2: Installation de Java
echo "☕ Étape 2: Installation de Java 11..."
apt install -y openjdk-11-jdk-headless

# Vérification de l'installation Java
echo "✅ Vérification de la version Java:"
java --version

# Étape 3: Installation de Jenkins
echo "🔧 Étape 3: Installation de Jenkins..."

# Téléchargement de la clé GPG Jenkins
echo "📥 Téléchargement de la clé GPG Jenkins..."
wget -q -O - https://pkg.jenkins.io/debian-stable/jenkins.io.key | gpg --dearmor -o /usr/share/keyrings/jenkins.gpg

# Ajout du repository Jenkins
echo "📝 Ajout du repository Jenkins..."
sh -c 'echo deb [signed-by=/usr/share/keyrings/jenkins.gpg] http://pkg.jenkins.io/debian-stable binary/ > /etc/apt/sources.list.d/jenkins.list'

# Mise à jour du cache
echo "🔄 Mise à jour du cache APT..."
apt update -y

# Installation de Jenkins
echo "⚙️  Installation du package Jenkins..."
apt install -y jenkins

# Étape 4: Gestion du service Jenkins
echo "🚀 Étape 4: Configuration du service Jenkins..."

# Démarrage de Jenkins
systemctl start jenkins

# Activation au démarrage
systemctl enable jenkins

# Attendre que Jenkins démarre
echo "⏳ Attente du démarrage de Jenkins (30 secondes)..."
sleep 30

# Vérification du statut
echo "✅ Vérification du statut de Jenkins:"
systemctl status jenkins --no-pager

# Étape 5: Configuration du Firewall
echo "🔥 Étape 5: Configuration du Firewall..."

# Vérifier si UFW est installé
if ! command -v ufw &> /dev/null; then
    echo "📦 Installation de UFW..."
    apt install -y ufw
fi

# Autoriser le port 8080
ufw allow 8080/tcp
ufw allow 80/tcp
ufw allow 22/tcp

# Activer UFW (avec confirmation automatique)
echo "y" | ufw enable

# Vérifier le statut UFW
echo "✅ Statut du firewall:"
ufw status

# Vérification du port d'écoute
echo "🔍 Vérification du port d'écoute Jenkins:"
ss -antpl | grep 8080 || echo "⚠️  Jenkins n'écoute pas encore sur le port 8080"

# Récupération du mot de passe initial
echo ""
echo "=========================================="
echo "✅ Installation terminée avec succès!"
echo "=========================================="
echo ""
echo "🔑 Mot de passe administrateur initial Jenkins:"
echo "-------------------------------------------"
cat /var/lib/jenkins/secrets/initialAdminPassword 2>/dev/null || echo "⚠️  Le fichier de mot de passe n'est pas encore disponible. Attendez quelques secondes."
echo "-------------------------------------------"
echo ""
echo "🌐 Accédez à Jenkins via:"
echo "   http://localhost:8080"
echo "   ou"
echo "   http://$(hostname -I | awk '{print $1}'):8080"
echo ""
echo "📝 Prochaines étapes:"
echo "   1. Ouvrez Jenkins dans votre navigateur"
echo "   2. Entrez le mot de passe ci-dessus"
echo "   3. Installez les plugins recommandés"
echo "   4. Créez votre premier utilisateur administrateur"
echo ""
echo "💡 Pour installer Nginx comme proxy inverse, exécutez:"
echo "   sudo bash install_nginx_proxy.sh"
echo ""
