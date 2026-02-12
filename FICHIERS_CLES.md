# 📁 Résumé des Fichiers Clés du Projet

## Backend Node.js (`library_api/`)

### Configuration & Initialisation

#### `server.js` ⭐
- **Rôle**: Point d'entrée principal du serveur Express
- **Fonctionnalité**: 
  - Initialise l'application Express
  - Configure les middlewares (CORS, JSON, logging)
  - Enregistre toutes les routes
  - Lance le serveur sur le port 3000
- **À savoir**: Affiche un ASCII art avec toutes les routes disponibles au démarrage

#### `config/db.js`
- **Rôle**: Gestion de la connexion à MySQL
- **Fonctionnalité**: 
  - Crée un pool de connexions réutilisables
  - Valide la connexion au démarrage
  - Exporte le pool pour utilisation dans les routes
- **À savoir**: Utilise `mysql2/promise` pour les async/await

#### `.env.example`
- **Rôle**: Template de configuration
- **Variables**: DB_HOST, DB_USER, DB_PASSWORD, DB_NAME, JWT_SECRET, PORT
- **À savoir**: Copier en `.env` et remplir avec vos valeurs réelles

### Middleware & Sécurité

#### `middleware/auth.js`
- **Rôle**: Validation JWT pour routes protégées
- **Fonctionnalité**: 
  - Vérifie la présence du token
  - Décode et valide le JWT
  - Attache les infos utilisateur à `req.user`
  - Refuse les requêtes non autorisées
- **À savoir**: Appliqué à tous les endpoints `/api/books`, `/api/loans`, `/api/statistics`

### Routes API

#### `routes/auth.js`
- **Endpoints**: 
  - `POST /register` - Création de compte
  - `POST /login` - Authentification
  - `POST /logout` - Déconnexion
- **Sécurité**: Bcrypt pour les mots de passe, JWT tokens
- **À savoir**: Pas besoin du middleware auth pour register/login

#### `routes/books.js`
- **Endpoints**: CRUD complet
  - `GET /` - Lister (paginé)
  - `GET /:id` - Détail
  - `POST /` - Créer
  - `PUT /:id` - Modifier
  - `DELETE /:id` - Supprimer
- **Sécurité**: Middleware JWT requis
- **À savoir**: Filtre automatiquement par `user_id` du token

#### `routes/loans.js`
- **Endpoints**: Gestion des emprunts
  - `GET /` - Lister avec filtres (active, returned, all)
  - `POST /` - Emprunter un livre
  - `PUT /:id/return` - Retourner un livre
  - `DELETE /:id` - Supprimer un emprunt
- **À savoir**: Met à jour automatiquement le statut du livre

#### `routes/statistics.js`
- **Endpoints**: Données d'analyse
  - `GET /` - Stats globales
  - `GET /by-category` - Par catégorie
  - `GET /top-books` - Tops des emprunts
- **À savoir**: Requêtes SQL complexes avec JOINs et GROUP BY

#### `routes/isbn.js`
- **Endpoints**: 
  - `GET /search/:isbn` - Lookup via OpenLibrary
- **À savoir**: API externe, peut être lent

### Données

#### `database_init.sql`
- **Rôle**: Script de création de la base de données
- **Tables**: users, books, loans, categories
- **À savoir**: Exécuter une seule fois avec: `mysql -u root -p < database_init.sql`

#### `package.json`
- **Scripts**: 
  - `npm start` → `node server.js`
  - `npm run dev` → `nodemon server.js`
- **Dépendances**: express, mysql2, jwt, bcryptjs, cors, dotenv

---

## Frontend Flutter (`lib/`)

### Point d'entrée

#### `main.dart` ⭐
- **Rôle**: Application principale
- **Contient**: 
  - Configuration de tous les providers
  - Configuration du thème Material Design 3
  - Navigation login/home
- **À savoir**: Tous les providers sont créés ici avec `MultiProvider`

### Modèles de Données

#### `models/user_model.dart`
- **Classe**: `UserModel`
- **Propriétés**: id, username, email, token
- **Méthodes**: `fromJson()`, `toJson()`, `copyWith()`

#### `models/book_model.dart`
- **Classe**: `BookModel`
- **Propriétés**: id, userId, title, author, isbn, status, coverImage, etc.
- **Getters**: `isAvailable`, `isBorrowed`

#### `models/loan_model.dart`
- **Classe**: `LoanModel`
- **Propriétés**: id, userId, bookId, borrowedAt, dueDate, returnedAt
- **Getters**: `isActive`, `isOverdue`

### Services

#### `services/api_service.dart`
- **Rôle**: Communication HTTP avec le backend
- **Méthodes**: 
  - `get()`, `post()`, `put()`, `delete()` - protégées
  - `postPublic()` - non protégées
  - Gestion du token JWT via `flutter_secure_storage`
- **À savoir**: Modifier `baseUrl` pour votre environnement

### Providers (Gestion d'état)

#### `providers/auth_provider.dart`
- **Responsabilités**: Authentification, session, déconnexion
- **État**: `_user`, `_isLoading`, `_errorMessage`
- **Méthodes**: `register()`, `login()`, `logout()`, `restoreSession()`

#### `providers/book_provider.dart`
- **Responsabilités**: CRUD des livres, pagination, recherche
- **État**: `_books`, `_selectedBook`, pagination info
- **Méthodes**: `fetchBooks()`, `createBook()`, `updateBook()`, `deleteBook()`, `searchBooks()`

#### `providers/loan_provider.dart`
- **Responsabilités**: Gestion des emprunts
- **État**: `_loans`, filtrage
- **Getters**: `activeLoans`, `returnedLoans`, `overdueLoans`
- **Méthodes**: `fetchLoans()`, `createLoan()`, `returnLoan()`

#### `providers/statistics_provider.dart`
- **Responsabilités**: Données d'analyse
- **État**: Stats globales, par catégorie, top books
- **Méthodes**: `loadAllStatistics()`, fetch individuels

### Pages (Écrans)

#### `pages/login_page.dart`
- **Affiche**: Formulaire de connexion
- **Validation**: Email, mot de passe minimum
- **Navigation**: Vers RegisterPage si pas de compte

#### `pages/register_page.dart`
- **Affiche**: Formulaire d'inscription
- **Validation**: Username, email, password match
- **Feedback**: Message de succès, erreurs en couleur rouge

#### `pages/home_page.dart` ⭐
- **Rôle**: Navigation principale
- **Contient**: BottomNavigationBar avec 3 onglets
  1. Livres (BooksListPage)
  2. Emprunts (LoansPage)
  3. Statistiques (StatisticsPage)

#### `pages/books_list_page.dart`
- **Affiche**: Liste des livres avec recherche et filtres
- **Actions**: Ajouter, modifier, supprimer livre
- **Filtres**: Par statut (tous, disponibles, empruntés)

#### `pages/book_details_page.dart`
- **Affiche**: Détails complets d'un livre
- **Actions**: Emprunter le livre
- **Image**: Logo du livre si disponible

#### `pages/add_edit_book_page.dart`
- **Affiche**: Formulaire d'ajout/modification
- **Champs**: Titre, auteur, ISBN, description, statut
- **Validation**: Titre et auteur obligatoires

#### `pages/loans_page.dart`
- **Affiche**: Liste des emprunts
- **Filtres**: Actifs, retournés, en retard
- **Actions**: Retourner un livre

#### `pages/statistics_page.dart`
- **Affiche**: Graphiques et KPIs
- **Données**: Total livres, emprunts, par statut, top books
- **Rafraîchissement**: Pull-to-refresh

### Widgets réutilisables

#### `widgets/custom_widgets.dart`
- **CustomTextField**: TextField validé personnalisé
- **PrimaryButton**: Bouton avec loading
- **InfoCard**: Affichage de statistiques
- **TagChip**: Tags personnalisés
- **Helpers**: `showSuccessSnackbar()`, `showErrorSnackbar()`

### Utilitaires

#### `utils/constants.dart`
- **Constants**: URLs API, longueurs minimales, labels
- **Maps**: Statuts de livre traduits
- **Fonctions**: Formatage date, validation email/password

---

## Documentation

### `SETUP_GUIDE.md` 📚
- Installation complète (backend et frontend)
- Configuration de la base de données
- Mode développement
- Tests des API

### `VERIFICATION_CHECKLIST.md` ✅
- Points à vérifier
- Commandes de test
- Dépannage commun

### `API_DOCUMENTATION.dart` 🔌
- Tous les endpoints avec corps/réponses
- Codes d'erreur
- Format des requêtes

---

## Clés à Retenir

### Backend
1. **Sécurité**: JWT + Bcrypt obligatoires
2. **Logs**: Affichés à chaque requête avec timestamp
3. **Base de données**: Pool de connexions pour performance
4. **Erreurs**: Format consistent JSON avec `error` field

### Frontend
1. **Providers**: ChangeNotifier pour chaque domaine
2. **API**: Stockage JWT secure, timeout 10s
3. **Navigation**: Named routes optionnelles mais recommandées
4. **State**: Spinner loading, messages d'erreur visibles

### Global
- **Validation**: Côté client (UX) ET côté serveur (sécurité)
- **Gestion d'erreurs**: Toujours affichée à l'utilisateur
- **Performance**: Pagination, indexation DB, compression

---

## Prochaines Améliorations

- [ ] Ajouter des tests unitaires
- [ ] Implémenter une API Gateway
- [ ] Ajouter websockets pour real-time
- [ ] Déployer sur cloud (Firebase, Heroku)
- [ ] Brancher Sentry pour monitoring

---
