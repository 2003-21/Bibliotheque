# Checklist d'Installation et Vérification

## Backend Node.js

### ✓ Vérifications à effectuer

- [ ] Node.js 14+ installé
  ```bash
  node --version
  npm --version
  ```

- [ ] MySQL installé et en cours d'exécution
  ```bash
  mysql --version
  mysql -u root -p  # Test de connexion
  ```

- [ ] Base de données initialisée
  ```bash
  mysql -u root -p < library_api/database_init.sql
  ```

- [ ] Dépendances npm installées
  ```bash
  cd library_api
  npm install
  ```

- [ ] Fichier .env créé avec les bonnes infos
  ```bash
  cp .env.example .env
  # Editer .env avec vos paramètres
  ```

- [ ] Serveur démarre correctement
  ```bash
  npm start
  # Affiche: 🚀 Serveur lancé sur http://localhost:3000
  ```

- [ ] Routes disponibles au démarrage (voir console)
  ```
  📌 GET /
  ✅ API Bibliothèque - Serveur actif
  ```

### Test des Routes Principales

- [ ] Inscription fonctionne
  ```bash
  curl -X POST http://localhost:3000/api/auth/register \
    -H "Content-Type: application/json" \
    -d '{"username":"test","email":"test@test.com","password":"password123"}'
  ```

- [ ] Connexion fonctionne et retourne un token JWT
  ```bash
  curl -X POST http://localhost:3000/api/auth/login \
    -H "Content-Type: application/json" \
    -d '{"email":"test@test.com","password":"password123"}'
  ```

- [ ] Les routes protégées refusent les requêtes sans token
  ```bash
  curl http://localhost:3000/api/books
  # Doit retourner: { "error": "Token manquant" }
  ```

---

## Frontend Flutter

### ✓ Vérifications à effectuer

- [ ] Flutter installé
  ```bash
  flutter --version
  ```

- [ ] Un émulateur est lancé ou un appareil physique connecté
  ```bash
  flutter devices
  ```

- [ ] Les dépendances Flutter sont installées
  ```bash
  flutter pub get
  ```

- [ ] Pas d'erreurs Dart
  ```bash
  flutter analyze
  # Doit être propre ou avec seulement des avertissements
  ```

- [ ] L'API baseUrl est correctement configurée
  - [ ] Fichier: `lib/services/api_service.dart`
  - [ ] `baseUrl = "http://localhost:3000/api"` (pour local)
  - [ ] Ou utiliser l'IP de votre machine pour un appareil physique

### Build et Lancement

- [ ] Application se compile sans erreur
  ```bash
  flutter run
  ```

- [ ] Pages de login/register s'affichent correctement

- [ ] Pas de plantage au démarrage

### Test d'Authentification

- [ ] Inscription fonctionne depuis l'app
  ```
  1. Cliquer sur "S'inscrire"
  2. Remplir le formulaire
  3. Cliquer sur "S'inscrire"
  4. Message de succès
  5. Retour à la page de connexion
  ```

- [ ] Connexion fonctionne depuis l'app
  ```
  1. Entrer email et mot de passe
  2. Cliquer sur "Connexion"
  3. Navigation vers HomePage
  ```

- [ ] Token est stocké localement (vérifiable avec débogage)

---

## Intégration Backend/Frontend

### ✓ Vérifications

- [ ] Erreur HTTP affichée clairement en cas d'erreur réseau

- [ ] Messages d'erreur du serveur affichés correctement

- [ ] Les pages se chargent après authentification

- [ ] Les données (livres, emprunts) se synchronisent correctement

---

## Dépannage

### Si le backend ne démarre pas

```bash
# Vérifier la syntaxe du .env
cat library_api/.env

# Vérifier la connexion MySQL
mysql -u root -p -e "USE biblioapp_db; SHOW TABLES;"

# Relancer avec plus de logs
NODE_ENV=development npm start
```

### Si l'app ne se connecte pas au backend

```bash
# 1. Vérifier que le serveur tourne
curl http://localhost:3000

# 2. Vérifier l'IP locale
ipconfig getifaddr en0  # Mac
ipconfig              # Windows

# 3. Mettre à jour api_service.dart avec l'adresse correcte

# 4. Vérifier les pare-feu
# - Windows: ouvrir port 3000
# - Mac/Linux: sudo lsof -i :3000
```

### Si les tables MySQL ne sont pas créées

```bash
# Exécuter manuellement le script
mysql -u root -p < library_api/database_init.sql

# Vérifier que les tables existent
mysql -u root -p -e "USE biblioapp_db; SHOW TABLES;"
```

### Si vous obtenez "Token invalide"

1. Supprimer le token stocké (déconnexion et reconnexion)
2. Vérifier que JWT_SECRET est identique dans .env et code
3. Vérifier que le token n'a pas expiré (7 jours)

---

## Prochaines Étapes (Optionnel)

- [ ] Ajouter la validation de formulaire côté serveur plus stricte
- [ ] Implémenter le rate limiting
- [ ] Ajouter des logs persistants
- [ ] Configurer HTTPS/SSL
- [ ] Mettre en place des tests automatisés
- [ ] Déployer sur un serveur de production
- [ ] Mettre en place une CI/CD

---

## Support

Pour les problèmes:
1. Vérifier les logs du serveur: `npm start`
2. Vérifier les logs de l'app: `flutter run -v`
3. Tester les API avec Postman
4. Consulter la documentation: `SETUP_GUIDE.md`

---
