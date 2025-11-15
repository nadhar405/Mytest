#!/bin/bash

# Script de configuration Nginx comme proxy inverse pour Jenkins
# TP 04 - Mise en place Jenkins
# Auteur: Assistant Blackbox
# Date: 15 Novembre 2025

set -e

echo "=========================================="
echo "Configuration Nginx comme proxy inverse"
echo "=========================================="
echo ""

# Vérifier si l'utilisateur est root
if [ "$EUID" -ne 0 ]; then 
    echo "⚠️  Ce script doit être exécuté en tant que root (sudo)"
    exit 1
fi

# Installation de Nginx
echo "📦 Installation de Nginx..."
apt install -y nginx

# Demander le nom de domaine ou utiliser l'IP
read -p "Entrez votre nom de domaine (ou appuyez sur Entrée pour utiliser l'IP locale): " DOMAIN_NAME

if [ -z "$DOMAIN_NAME" ]; then
    DOMAIN_NAME=$(hostname -I | awk '{print $1}')
    echo "ℹ️  Utilisation de l'IP: $DOMAIN_NAME"
fi

# Création du fichier de configuration Nginx
echo "📝 Création de la configuration Nginx..."
cat > /etc/nginx/conf.d/jenkins.conf << EOF
server {
    listen 80;
    
    server_name $DOMAIN_NAME;
    
    location / {
        proxy_set_header Host \$host:\$server_port;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_pass http://127.0.0.1:8080;
        proxy_read_timeout 90;
        proxy_http_version 1.1;
        proxy_request_buffering off;
        add_header 'X-SSH-Endpoint' '$DOMAIN_NAME:50022' always;
    }
}
EOF

# Vérification de la configuration Nginx
echo "🔍 Vérification de la configuration Nginx..."
nginx -t

if [ $? -eq 0 ]; then
    echo "✅ Configuration Nginx valide"
else
    echo "❌ Erreur dans la configuration Nginx"
    exit 1
fi

# Redémarrage de Nginx
echo "🔄 Redémarrage de Nginx..."
systemctl restart nginx
systemctl enable nginx

# Configuration de Jenkins pour écouter uniquement sur localhost
echo "🔧 Configuration de Jenkins pour écouter sur localhost uniquement..."

# Backup du fichier de configuration
cp /etc/default/jenkins /etc/default/jenkins.backup 2>/dev/null || true

# Modification de la configuration Jenkins
if [ -f /etc/default/jenkins ]; then
    sed -i 's/JENKINS_ARGS="--webroot=\/var\/cache\/$NAME\/war --httpPort=$HTTP_PORT"/JENKINS_ARGS="--webroot=\/var\/cache\/$NAME\/war --httpPort=$HTTP_PORT --httpListenAddress=127.0.0.1"/' /etc/default/jenkins
    
    # Redémarrage de Jenkins
    echo "🔄 Redémarrage de Jenkins..."
    systemctl restart jenkins
    
    echo "⏳ Attente du redémarrage de Jenkins (20 secondes)..."
    sleep 20
fi

# Vérification du statut
echo "✅ Vérification des services:"
echo ""
echo "Nginx:"
systemctl status nginx --no-pager | head -n 5
echo ""
echo "Jenkins:"
systemctl status jenkins --no-pager | head -n 5

echo ""
echo "=========================================="
echo "✅ Configuration terminée avec succès!"
echo "=========================================="
echo ""
echo "🌐 Accédez maintenant à Jenkins via:"
echo "   http://$DOMAIN_NAME"
echo ""
echo "📝 Jenkins écoute maintenant uniquement sur localhost:8080"
echo "   et Nginx fait office de proxy inverse sur le port 80"
echo ""
