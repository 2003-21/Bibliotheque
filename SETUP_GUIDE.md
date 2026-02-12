# Bibliothèque en Ligne - Guide Complet

Application mobile de gestion de bibliothèque avec **Flutter** (Frontend) et **Node.js + MySQL** (Backend).

## 📋 Structure du Projet

```
biblioapp/
├── lib/                          # Frontend Flutter
│   ├── main.dart                 # Point d'entrée principal
│   ├── models/                   # Modèles de données
│   │   ├── user_model.dart
│   │   ├── book_model.dart
│   │   └── loan_model.dart
│   ├── services/
│   │   └── api_service.dart      # Communication HTTP avec le backend
│   ├── providers/                # Gestion d'état (Provider pattern)
│   │   ├── auth_provider.dart
│   │   ├── book_provider.dart
│   │   ├── loan_provider.dart
│   │   └── statistics_provider.dart
│   ├── pages/                    # Écrans de l'application
│   │   ├── login_page.dart
│   │   ├── register_page.dart
│   │   ├── home_page.dart
│   │   ├── books_list_page.dart
│   │   ├── book_details_page.dart
│   │   ├── add_edit_book_page.dart
│   │   ├── loans_page.dart
│   │   └── statistics_page.dart
│   └── widgets/                  # Widgets réutilisables
│       └── custom_widgets.dart
├── library_api/                  # Backend Node.js
│   ├── server.js                 # Point d'entrée du serveur
│   ├── package.json              # Dépendances npm
│   ├── config/
│   │   └── db.js                 # Configuration MySQL
│   ├── middleware/
│   │   └── auth.js               # Middleware JWT
│   ├── routes/
│   │   ├── auth.js               # Routes d'authentification
│   │   ├── books.js              # Routes CRUD livres
│   │   ├── loans.js              # Routes CRUD emprunts
│   │   ├── statistics.js         # Routes statistiques
│   │   └── isbn.js               # Routes ISBN lookup
│   ├── database_init.sql         # Script d'initialisation MySQL
│   └── .env.example              # Exemple de fichier de configuration
├── pubspec.yaml                  # Dépendances Flutter
└── README.md                     # Ce fichier
```

---

## 🚀 Installation et Configuration

### Backend (Node.js)

#### 1. **Prérequis**
- Node.js 14+ installé
- MySQL installé et en cours d'exécution
- npm ou yarn

#### 2. **Initialisation de la base de données**

```bash
mysql -u root -p < library_api/database_init.sql
```

Cela crée:
- La base de données `biblioapp_db`
- Tables: `users`, `books`, `loans`, `categories`

#### 3. **Installation des dépendances**

```bash
cd library_api
npm install
```

#### 4. **Configuration de l'environnement**

```bash
# Copier le fichier exemple
cp .env.example .env

# Éditer .env avec vos paramètres
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=votre_mot_de_passe
DB_NAME=biblioapp_db
JWT_SECRET=secret_key_123
PORT=3000
```

#### 5. **Lancer le serveur**

```bash
npm start
# ou pour le développement avec rechargement automatique:
npm install -g nodemon
nodemon server.js
```

Le serveur démarrera sur `http://localhost:3000`

---

### Frontend (Flutter)

#### 1. **Prérequis**
- Flutter SDK installé (version 3.0+)
- Un émulateur ou appareil physique

#### 2. **Installation des dépendances**

```bash
flutter pub get
```

#### 3. **Configuration de l'API**

Éditer `lib/services/api_service.dart` et vérifier le `baseUrl`:

```dart
static const String baseUrl = "http://localhost:3000/api";
```

Pour un appareil physique: remplacer `localhost` par l'IP de votre machine.

#### 4. **Lancer l'application**

```bash
flutter run
```

---

## 🔐 Architecture et Authentification

### Backend - Sécurité

1. **JWT (JSON Web Tokens)**
   - Token généré lors du login
   - Stocké côté client dans FlutterSecureStorage
   - Validé pour chaque requête protégée

2. **Mot de passe**
   - Hash avec bcrypt (10 rounds)
   - Jamais stocké en clair

3. **Routes protégées**
   - Middleware JWT sur `/api/books`, `/api/loans`, `/api/statistics`
   - Seules les routes `/api/auth/register` et `/api/auth/login` sont publiques

### Frontend - Gestion d'état

**Provider Pattern** pour une gestion centralisée:

- `AuthProvider`: Connexion, inscription, session
- `BookProvider`: Liste, CRUD des livres
- `LoanProvider`: Gestion des emprunts
- `StatisticsProvider`: Données d'analyse

---

## 📱 Fonctionnalités

### ✅ Authentification
- [x] Inscription avec validation
- [x] Connexion avec JWT
- [x] Déconnexion
- [x] Gestion de session

### 📚 Gestion des livres
- [x] Lister les livres (paginé)
- [x] Ajouter un livre
- [x] Modifier un livre
- [x] Supprimer un livre
- [x] Recherche par titre/auteur
- [x] Filtrer par statut

### 🎫 Gestion des emprunts
- [x] Emprunter un livre
- [x] Retourner un livre
- [x] Voir l'historique
- [x] Alerter les emprunts en retard

### 📊 Statistiques
- [x] Total de livres
- [x] Emprunts actifs/retournés
- [x] Livres par statut
- [x] Livres les plus empruntés
- [x] Données par catégorie

### 🎨 Interface
- [x] Design moderne avec Material Design 3
- [x] Navigation par BottomNavigationBar
- [x] Formulaires validés
- [x] Messages d'erreur/succès

---

## 🧪 Test des API

### Avec curl ou Postman

#### Inscription
```bash
POST http://localhost:3000/api/auth/register
Content-Type: application/json

{
  "username": "john_doe",
  "email": "john@example.com",
  "password": "password123"
}
```

#### Connexion
```bash
POST http://localhost:3000/api/auth/login
Content-Type: application/json

{
  "email": "john@example.com",
  "password": "password123"
}

# Réponse:
{
  "token": "eyJhbGc...",
  "user": { "id": 1, "username": "john_doe", "email": "john@example.com" }
}
```

#### Créer un livre
```bash
POST http://localhost:3000/api/books
Content-Type: application/json
Authorization: Bearer eyJhbGc...

{
  "title": "Flutter Guide",
  "author": "John Smith",
  "isbn": "123456789",
  "description": "Un guide complet de Flutter",
  "status": "available"
}
```

---

## 🐛 Dépannage

### L'application ne se connecte pas au serveur

1. Vérifier que le serveur Node.js tourne: `http://localhost:3000`
2. Si sur un appareil physique, vérifier que le WiFi est sur le même réseau
3. Remplacer `localhost` par l'IP locale de votre machine

### Erreur "Database connection failed"

```bash
# Vérifier que MySQL tourne
mysql -u root

# Vérifier la configuration dans .env
# Vérifier les identifiants DB
```

### Erreur 401 Unauthorized

- Token expiré ou invalide
- Ajouter un nouveau login
- Vérifier le JWT_SECRET dans .env

---

## 📝 Points importants

### Pour le développement

1. **Hot Reload Flutter**
   ```bash
   flutter run -v  # Verbose mode
   ```

2. **Logs du serveur**
   Activé par défaut dans `server.js` avec `console.log`

3. **Base de données**
   - Tables avec index sur `user_id`, `status`, `returned_at`
   - Utilisation de transactions pour les opérations critiques

### Pour la production

1. **Backend**
   - Ajouter des validations d'entrée strictes
   - Implémenter le rate limiting
   - Checker les dépendances de sécurité: `npm audit`
   - Utiliser des variables d'environnement sécurisées

2. **Frontend**
   - Build release: `flutter build apk`
   - Minification activée par défaut
   - Certificat SSL pour HTTPS

3. **Base de données**
   - Backups réguliers
   - Monitoring des performances
   - Archivage des données anciennes

---

## 📚 Documentation supplémentaire

- [Flutter Documentation](https://flutter.dev)
- [Provider Package](https://pub.dev/packages/provider)
- [Express.js Guide](https://expressjs.com)
- [MySQL Documentation](https://dev.mysql.com/doc)
- [JWT.io](https://jwt.io)

---

## 📄 Licence

Projet libre d'utilisation à titre d'exemple éducatif.

---

## ✨ Améliorations futures possibles

- [ ] Push notifications pour les emprunts en retard
- [ ] Intégration avec OpenLibrary API pour récupérer les données ISBN
- [ ] Scan de code-barres sur les appareils physiques
- [ ] Export PDF des statistiques
- [ ] Mode hors ligne avec synchronisation
- [ ] Partage de livres entre utilisateurs
- [ ] Évaluations et commentaires sur les livres
- [ ] Calendrier de retour
- [ ] Notifications par email
