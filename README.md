# 📚 Bibliothèque en Ligne - Application Mobile Complète

Application de gestion de bibliothèque personnelle avec **Flutter** (Frontend) + **Node.js + MySQL** (Backend).

## 🎯 Fonctionnalités Principales

✅ **Authentification sécurisée** - Inscription, connexion avec JWT  
✅ **Gestion complet des livres** - CRUD avec recherche et filtres  
✅ **Système d'emprunts** - Emprunter, retourner, historique  
✅ **Statistiques en temps réel** - Graphiques et KPIs  
✅ **Interface moderne** - Material Design 3, responsive  
✅ **API bien documentée** - Endpoints REST avec validation  
✅ **Sécurité renforcée** - Bcrypt, JWT, protection SQL injection  

## 🚀 Démarrage Rapide

### Ultra-rapide (Scripts automatisés)

**Linux/macOS:**
```bash
chmod +x start.sh && ./start.sh
```

**Windows:**
```bash
start.bat
```

### Manuel

**1️⃣ Backend:**
```bash
cd library_api
cp .env.example .env
npm install && npm start
```

**2️⃣ Frontend (dans un autre terminal):**
```bash
flutter pub get
flutter run
```

## 📁 Structure du Projet

```
biblioapp/
├── lib/                       # Frontend Flutter
│   ├── main.dart             # App principale
│   ├── models/               # Modèles (User, Book, Loan)
│   ├── services/             # API Service
│   ├── providers/            # Gestion d'état
│   ├── pages/                # Écrans (login, home, etc)
│   └── widgets/              # Composants réutilisables
├── library_api/              # Backend Node.js
│   ├── server.js             # Point d'entrée
│   ├── routes/               # Routes API
│   └── database_init.sql     # Create tables
└── 📚 Docs
    ├── SETUP_GUIDE.md
    ├── VERIFICATION_CHECKLIST.md
    ├── FICHIERS_CLES.md
    └── API_DOCUMENTATION.dart
```

## 🔑 Prérequis

- Node.js 14+, Flutter 3.0+, MySQL 5.7+

## 📊 API Endpoints

| Endpoint | Type | Description |
|----------|------|-------------|
| `/api/auth/register` | POST | Inscription |
| `/api/auth/login` | POST | Connexion |
| `/api/books` | GET/POST | CRUD Livres |
| `/api/loans` | GET/POST | Emprunts |
| `/api/statistics` | GET | Statistiques |

## 📚 Complète Documentation

- **SETUP_GUIDE.md** - Installation détaillée
- **VERIFICATION_CHECKLIST.md** - Tests et dépannage
- **FICHIERS_CLES.md** - Architecture
- **API_DOCUMENTATION.dart** - Documentation API

## 🌟 Stack Technologique

- **Frontend**: Flutter/Dart + Provider
- **Backend**: Node.js/Express + MySQL
- **Auth**: JWT + Bcrypt
- **Architecture**: REST API + Provider Pattern

---

**Démarrage:** `./start.sh` ou `start.bat` 🚀

