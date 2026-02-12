# Exemples d'appels API pour tester votre serveur Railway
# Remplacez <VOTRE_URL_RAILWAY> par votre URL réelle

## Commandes à exécuter dans PowerShell ou Terminal

# ========================================
# 1. HEALTH CHECK - Vérifier que le serveur est actif
# ========================================
curl https://<VOTRE_URL_RAILWAY>/

# Résultat attendu :
# {"message":"✅ API Bibliothèque - Serveur actif"}


# ========================================
# 2. AUTHENTIFICATION
# ========================================

# Créer un nouvel utilisateur (Register)
curl -X POST https://<VOTRE_URL_RAILWAY>/api/auth/register `
  -H "Content-Type: application/json" `
  -d @'{
    "username": "testuser",
    "email": "test@example.com",
    "password": "Password123"
  }'

# Se connecter (Login)
curl -X POST https://<VOTRE_URL_RAILWAY>/api/auth/login `
  -H "Content-Type: application/json" `
  -d @'{
    "email": "test@example.com",
    "password": "Password123"
  }'

# Copier le TOKEN du résultat login


# ========================================
# 3. LIVRES - Avec authentification
# ========================================

# Lister tous les livres
$token = "VOTRE_TOKEN_ICI"

curl -X GET https://<VOTRE_URL_RAILWAY>/api/books `
  -H "Authorization: Bearer $token"

# Ajouter un nouveau livre
curl -X POST https://<VOTRE_URL_RAILWAY>/api/books `
  -H "Content-Type: application/json" `
  -H "Authorization: Bearer $token" `
  -d @'{
    "title": "Mon Premier Livre",
    "author": "John Doe",
    "isbn": "978-3-16-148410-0",
    "description": "Description du livre",
    "category_id": 1
  }'

# Récupérer les détails d'un livre (remplacez 1 par l'ID)
curl -X GET https://<VOTRE_URL_RAILWAY>/api/books/1 `
  -H "Authorization: Bearer $token"


# ========================================
# 4. EMPRUNTS (LOANS)
# ========================================

# Lister les emprunts de l'utilisateur
curl -X GET https://<VOTRE_URL_RAILWAY>/api/loans `
  -H "Authorization: Bearer $token"

# Créer un emprunt (remplacez 1 par l'ID du livre)
curl -X POST https://<VOTRE_URL_RAILWAY>/api/loans `
  -H "Content-Type: application/json" `
  -H "Authorization: Bearer $token" `
  -d @'{
    "book_id": 1,
    "due_date": "2024-03-15"
  }'

# Retourner un livre (remplacez 1 par l'ID de l'emprunt)
curl -X PUT https://<VOTRE_URL_RAILWAY>/api/loans/1/return `
  -H "Authorization: Bearer $token"


# ========================================
# 5. STATISTIQUES
# ========================================

# Récupérer les statistiques
curl -X GET https://<VOTRE_URL_RAILWAY>/api/statistics `
  -H "Authorization: Bearer $token"


# ========================================
# COMMENT UTILISER CES COMMANDES
# ========================================

# 1. Ouvrez PowerShell ou Terminal
# 2. Remplacez <VOTRE_URL_RAILWAY> par votre URL réelle
#    Exemple: https://bibliothèque.railway.app
# 3. Copiez-collez les commandes une par une
# 4. Vérifiez les résultats JSON

# ========================================
# EXEMPLE AVEC POSTMAN ou Insomnia
# ========================================

# Si vous préférez une interface graphique :
# 1. Téléchargez Postman : https://www.postman.com/downloads/
# 2. Créez une collection "Bibliothèque API"
# 3. Importez les requêtes dans Postman
# 4. Testez facilement avec l'interface

# ========================================
# ERREURS COURANTES
# ========================================

# "Connection refused" → Vérifiez l'URL Railway
# "Unauthorized" → Le token est invalide ou expiré
# "404 Not Found" → L'endpoint n'existe pas
# "500 Internal Server Error" → Vérifiez les logs du serveur Railway

# ========================================
# VOIR LES LOGS RAILWAY
# ========================================

# 1. Dashboard Railway → Sélectionnez le service Node.js
# 2. Onglet "Logs"
# 3. Vous verrez toutes les requêtes et erreurs en temps réel
