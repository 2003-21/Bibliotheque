#!/usr/bin/env pwsh
# Checklist pour déploiement Railway
# Exécutez ce script PowerShell pour suivre votre progression

Write-Host "╔══════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║     Checklist Déploiement Railway - Bibliothèque       ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Variables pour suivi
$completed = 0
$total = 12

# Fonction pour afficher la progression
function Show-Progress {
    param(
        [string]$Step,
        [string]$Description
    )
    Write-Host "[$($completed)/$($total)] $($Step)" -ForegroundColor Yellow
    Write-Host "     $($Description)" -ForegroundColor Gray
}

Write-Host "📋 PHASE 1: PRÉPARATION" -ForegroundColor Magenta
Write-Host "═" * 55
Write-Host ""

Show-Progress "ÉTAPE 1" "Créer compte Railway"
Write-Host "   ✓ Allez sur https://railway.app"
Write-Host "   ✓ Connectez-vous avec GitHub"
$completed++

Write-Host ""
Show-Progress "ÉTAPE 2" "Créer un nouveau projet"
Write-Host "   ✓ Cliquez 'New Project'"
Write-Host "   ✓ Sélectionnez votre repo biblioapp"
$completed++

Write-Host ""
Show-Progress "ÉTAPE 3" "Ajouter le service MySQL"
Write-Host "   ✓ Cliquez '+ Add' dans votre projet"
Write-Host "   ✓ Sélectionnez 'MySQL'"
Write-Host "   ✓ Attendez la création"
$completed++

Write-Host ""
Write-Host "📋 PHASE 2: CREDENTIALS" -ForegroundColor Magenta
Write-Host "═" * 55
Write-Host ""

Show-Progress "ÉTAPE 4" "Noter vos identifiants Railway"
Write-Host "   ✓ Cliquez sur le service MySQL"
Write-Host "   ✓ Onglet 'Connect'"
Write-Host "   ✓ Notez ces valeurs :"
Write-Host "      - MYSQLHOST   : ____________________________"
Write-Host "      - MYSQLUSER   : ____________________________"
Write-Host "      - MYSQLPASSWORD : ____________________________"
Write-Host "      - MYSQLDATABASE : ____________________________"
$completed++

Write-Host ""
Write-Host "📋 PHASE 3: IMPORT DE DONNÉES" -ForegroundColor Magenta  
Write-Host "═" * 55
Write-Host ""

Show-Progress "ÉTAPE 5" "Importer votre fichier SQL"
Write-Host "   Option A (Recommandé) :"
Write-Host "      ✓ Ouvrez MySQL Workbench"
Write-Host "      ✓ Créez une connexion avec les credentials"
Write-Host "      ✓ Importez 127_0_0_1.sql"
Write-Host ""
Write-Host "   Option B (Ligne de commande) :"
Write-Host "      ✓ Double-cliquez sur 'import_railway.bat'"
Write-Host "      ✓ Entrez vos credentials"
Write-Host "      ✓ Attendez l'importation"
$completed++

Write-Host ""
Show-Progress "ÉTAPE 6" "Vérifier l'import"
Write-Host "   ✓ Connectez-vous à Railway MySQL"
Write-Host "   ✓ Vérifiez que les tables existent"
Write-Host "   ✓ Comptez le nombre de lignes"
$completed++

Write-Host ""
Write-Host "📋 PHASE 4: CONFIGURATION" -ForegroundColor Magenta
Write-Host "═" * 55
Write-Host ""

Show-Progress "ÉTAPE 7" "Configurer .env"
Write-Host "   ✓ Ouvrez library_api/.env"
Write-Host "   ✓ Remplacez DB_HOST, DB_USER, DB_PASSWORD, DB_NAME"
Write-Host "   ✓ Vérifiez JWT_SECRET (garder secret)"
$completed++

Write-Host ""
Write-Host "📋 PHASE 5: DÉPLOIEMENT" -ForegroundColor Magenta
Write-Host "═" * 55
Write-Host ""

Show-Progress "ÉTAPE 8" "Pousser le code sur GitHub"
Write-Host "   ✓ git add ."
Write-Host "   ✓ git commit -m 'Railway deployment'"
Write-Host "   ✓ git push"
$completed++

Write-Host ""
Show-Progress "ÉTAPE 9" "Déployer sur Railway"
Write-Host "   ✓ Railway détecte automatiquement le push"
Write-Host "   ✓ Le déploiement se fait avec 'npm start'"
Write-Host "   ✓ Attendez le statut 'Running'"
$completed++

Write-Host ""
Show-Progress "ÉTAPE 10" "Configurer variables Railway"
Write-Host "   ✓ Service Node.js → Variables"
Write-Host "   ✓ Vérifiez DB_HOST, DB_USER, DB_PASSWORD, DB_NAME"
Write-Host "   ✓ Les variables MySQL doivent être liées"
$completed++

Write-Host ""
Write-Host "📋 PHASE 6: VÉRIFICATION" -ForegroundColor Magenta
Write-Host "═" * 55
Write-Host ""

Show-Progress "ÉTAPE 11" "Tester l'API"
Write-Host "   ✓ Copiez l'URL de votre service Node.js"
Write-Host "   ✓ Ouvrez dans le navigateur : https://<url>/api"
Write-Host "   ✓ Vous devez voir : {'message': '✅ API Bibliothèque...'}"
$completed++

Write-Host ""
Show-Progress "ÉTAPE 12" "Mettre à jour Flutter"
Write-Host "   ✓ Ouvrez lib/services/api_service.dart"
Write-Host "   ✓ Remplacez BASE_URL par votre URL Railway"
Write-Host "   ✓ Testez votre app Flutter"
$completed++

Write-Host ""
Write-Host "═" * 55
Write-Host "✅ TERMINÉ! Votre application est en ligne!" -ForegroundColor Green
Write-Host "═" * 55
Write-Host ""
Write-Host "Résumé :" -ForegroundColor Cyan
Write-Host "  ✓ Base de données sur Railway"
Write-Host "  ✓ API Node.js déployée"
Write-Host "  ✓ Variables d'environnement configurées"
Write-Host "  ✓ Flutter connectée à l'API en ligne"
Write-Host ""
Write-Host "Prochaines étapes :" -ForegroundColor Yellow
Write-Host "  1. Configurer un domaine personnalisé"
Write-Host "  2. Ajouter SSL/TLS"
Write-Host "  3. Mettre en place la sauvegarde des données"
Write-Host "  4. Configurer les logs et monitoring"
Write-Host ""
Write-Host "Documentation :" -ForegroundColor Yellow
Write-Host "  • RAILWAY_DEPLOYMENT_GUIDE.md"
Write-Host "  • library_api/RAILWAY_CONFIG.md"
Write-Host "  • https://docs.railway.app/"
