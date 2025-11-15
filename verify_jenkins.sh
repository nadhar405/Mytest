#!/bin/bash

# Script de vérification de l'installation Jenkins
# TP 04 - Mise en place Jenkins
# Auteur: Assistant Blackbox
# Date: 15 Novembre 2025

echo "=========================================="
echo "Vérification de l'installation Jenkins"
echo "=========================================="
echo ""

# Couleurs pour l'affichage
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Fonction de vérification
check_status() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ $1${NC}"
        return 0
    else
        echo -e "${RED}❌ $1${NC}"
        return 1
    fi
}

# 1. Vérifier si Java est installé
echo "1️⃣  Vérification de Java..."
java --version > /dev/null 2>&1
check_status "Java est installé"
if [ $? -eq 0 ]; then
    java --version | head -n 1
fi
echo ""

# 2. Vérifier si Jenkins est installé
echo "2️⃣  Vérification du package Jenkins..."
dpkg -l | grep jenkins > /dev/null 2>&1
check_status "Package Jenkins est installé"
echo ""

# 3. Vérifier le service Jenkins
echo "3️⃣  Vérification du service Jenkins..."
systemctl is-active jenkins > /dev/null 2>&1
check_status "Service Jenkins est actif"

systemctl is-enabled jenkins > /dev/null 2>&1
check_status "Service Jenkins est activé au démarrage"
echo ""

# 4. Vérifier le port d'écoute
echo "4️⃣  Vérification du port d'écoute..."
ss -antpl | grep 8080 > /dev/null 2>&1
check_status "Jenkins écoute sur le port 8080"
if [ $? -eq 0 ]; then
    ss -antpl | grep 8080
fi
echo ""

# 5. Vérifier le firewall
echo "5️⃣  Vérification du firewall UFW..."
if command -v ufw &> /dev/null; then
    ufw status | grep "Status: active" > /dev/null 2>&1
    check_status "UFW est actif"
    
    ufw status | grep "8080" > /dev/null 2>&1
    check_status "Port 8080 est autorisé dans UFW"
    
    echo ""
    echo "Règles UFW actuelles:"
    ufw status numbered | grep -E "(8080|80|22)"
else
    echo -e "${YELLOW}⚠️  UFW n'est pas installé${NC}"
fi
echo ""

# 6. Vérifier Nginx (si installé)
echo "6️⃣  Vérification de Nginx (optionnel)..."
if command -v nginx &> /dev/null; then
    systemctl is-active nginx > /dev/null 2>&1
    check_status "Nginx est actif"
    
    if [ -f /etc/nginx/conf.d/jenkins.conf ]; then
        echo -e "${GREEN}✅ Configuration Nginx pour Jenkins trouvée${NC}"
    else
        echo -e "${YELLOW}⚠️  Configuration Nginx pour Jenkins non trouvée${NC}"
    fi
else
    echo -e "${YELLOW}⚠️  Nginx n'est pas installé${NC}"
fi
echo ""

# 7. Vérifier les fichiers Jenkins
echo "7️⃣  Vérification des fichiers Jenkins..."
if [ -d /var/lib/jenkins ]; then
    echo -e "${GREEN}✅ Répertoire Jenkins existe: /var/lib/jenkins${NC}"
    echo "   Taille: $(du -sh /var/lib/jenkins | cut -f1)"
else
    echo -e "${RED}❌ Répertoire Jenkins n'existe pas${NC}"
fi

if [ -f /var/lib/jenkins/secrets/initialAdminPassword ]; then
    echo -e "${GREEN}✅ Fichier de mot de passe initial existe${NC}"
else
    echo -e "${YELLOW}⚠️  Fichier de mot de passe initial n'existe pas (normal si déjà configuré)${NC}"
fi
echo ""

# 8. Vérifier les logs
echo "8️⃣  Dernières lignes des logs Jenkins..."
if [ -f /var/log/jenkins/jenkins.log ]; then
    echo "-------------------------------------------"
    tail -n 5 /var/log/jenkins/jenkins.log
    echo "-------------------------------------------"
else
    echo -e "${YELLOW}⚠️  Fichier de log non trouvé${NC}"
fi
echo ""

# 9. Test de connectivité
echo "9️⃣  Test de connectivité HTTP..."
if command -v curl &> /dev/null; then
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080 2>/dev/null)
    if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "403" ]; then
        echo -e "${GREEN}✅ Jenkins répond sur http://localhost:8080 (Code: $HTTP_CODE)${NC}"
    else
        echo -e "${RED}❌ Jenkins ne répond pas correctement (Code: $HTTP_CODE)${NC}"
    fi
else
    echo -e "${YELLOW}⚠️  curl n'est pas installé, impossible de tester${NC}"
fi
echo ""

# 10. Résumé et informations d'accès
echo "=========================================="
echo "📊 RÉSUMÉ"
echo "=========================================="
echo ""

# Récupérer l'IP
IP_ADDRESS=$(hostname -I | awk '{print $1}')

echo "🌐 URLs d'accès Jenkins:"
echo "   - Local: http://localhost:8080"
echo "   - Réseau: http://$IP_ADDRESS:8080"

if command -v nginx &> /dev/null && systemctl is-active nginx > /dev/null 2>&1; then
    echo "   - Via Nginx: http://$IP_ADDRESS"
fi
echo ""

# Afficher le mot de passe si disponible
if [ -f /var/lib/jenkins/secrets/initialAdminPassword ]; then
    echo "🔑 Mot de passe administrateur initial:"
    echo "-------------------------------------------"
    cat /var/lib/jenkins/secrets/initialAdminPassword
    echo "-------------------------------------------"
    echo ""
fi

# Commandes utiles
echo "📝 Commandes utiles:"
echo "   - Voir les logs: sudo journalctl -u jenkins -f"
echo "   - Redémarrer: sudo systemctl restart jenkins"
echo "   - Statut: sudo systemctl status jenkins"
echo ""

# Vérifier s'il y a des problèmes
ISSUES=0

systemctl is-active jenkins > /dev/null 2>&1 || ((ISSUES++))
ss -antpl | grep 8080 > /dev/null 2>&1 || ((ISSUES++))

if [ $ISSUES -eq 0 ]; then
    echo -e "${GREEN}✅ Tout semble fonctionner correctement!${NC}"
else
    echo -e "${RED}⚠️  $ISSUES problème(s) détecté(s). Consultez les détails ci-dessus.${NC}"
fi

echo ""
echo "=========================================="
