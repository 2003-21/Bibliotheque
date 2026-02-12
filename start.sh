#!/bin/bash
# Script de démarrage rapide du projet
# Usage: chmod +x start.sh && ./start.sh

echo "=========================================="
echo "🚀 Démarrage du Projet Bibliothèque"
echo "=========================================="

# Couleurs pour les outputs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Vérifications
echo -e "\n${YELLOW}[1/4] Vérifications des prérequis...${NC}"

# Node.js
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ Node.js non trouvé${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Node.js installé: $(node --version)${NC}"

# MySQL
if ! command -v mysql &> /dev/null; then
    echo -e "${RED}❌ MySQL non trouvé${NC}"
    exit 1
fi
echo -e "${GREEN}✅ MySQL installé: $(mysql --version)${NC}"

# Flutter
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter non trouvé${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Flutter installé: $(flutter --version | head -n 1)${NC}"

# Configuration Backend
echo -e "\n${YELLOW}[2/4] Configuration du backend...${NC}"

cd library_api

if [ ! -f .env ]; then
    echo -e "${YELLOW}Création du fichier .env...${NC}"
    cp .env.example .env
    echo -e "${YELLOW}⚠️  Veuillez éditer library_api/.env avec vos paramètres MySQL${NC}"
    read -p "Appuyez sur ENTER après avoir édité .env"
fi

if [ ! -d node_modules ]; then
    echo -e "${YELLOW}Installation des dépendances npm...${NC}"
    npm install
fi
echo -e "${GREEN}✅ Backend configuré${NC}"

cd ..

# Configuration Frontend
echo -e "\n${YELLOW}[3/4] Configuration du frontend...${NC}"

if [ ! -d build ] || [ ! -d .dart_tool ]; then
    echo -e "${YELLOW}Installation des dépendances Flutter...${NC}"
    flutter pub get
fi
echo -e "${GREEN}✅ Frontend configuré${NC}"

# Lancement
echo -e "\n${YELLOW}[4/4] Lancement des services...${NC}"

# Backend en background
echo -e "${GREEN}🔵 Démarrage du backend...${NC}"
cd library_api
npm start &
BACKEND_PID=$!
cd ..
echo -e "${GREEN}✅ Backend lancé (PID: $BACKEND_PID)${NC}"

# Attendre que le serveur soit prêt
sleep 3

echo -e "\n${GREEN}=========================================="
echo "✅ Projet Prêt!"
echo "=========================================="
echo -e "\n${YELLOW}Services lancés:${NC}"
echo -e "  🔵 Backend: http://localhost:3000"
echo -e "  📱 Frontend: flutter run (dans un autre terminal)"
echo -e "\n${YELLOW}Pour arrêter le backend:${NC}"
echo -e "  kill $BACKEND_PID"
echo -e "\n${YELLOW}Documentation:${NC}"
echo -e "  📚 SETUP_GUIDE.md"
echo -e "  ✅ VERIFICATION_CHECKLIST.md"
echo -e "  🔌 API_DOCUMENTATION.md"
echo -e "=========================================="
echo -e "\nFrontend: ${YELLOW}flutter run${NC}"
