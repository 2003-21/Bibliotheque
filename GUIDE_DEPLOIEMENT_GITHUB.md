# Guide de déploiement GitHub

Ce guide explique comment pousser votre projet sur GitHub et le connecter à Railway pour un déploiement continu.

## 1. Initialiser le dépôt Git (si ce n'est pas déjà fait)

```sh
git init
git add .
git commit -m "Initial commit"
```

## 2. Créer un nouveau dépôt sur GitHub
- Rendez-vous sur https://github.com/new
- Nommez le dépôt (ex: `biblioapp`)
- Ne cochez aucune option d'initialisation (README, .gitignore, etc.)

## 3. Lier le dépôt local à GitHub

```sh
git remote add origin https://github.com/<VOTRE_UTILISATEUR>/<VOTRE_DEPOT>.git
git branch -M main
git push -u origin main
```

## 4. Vérifier que `.gitignore` protège bien vos secrets
- Les fichiers `.env`, scripts, et guides générés NE DOIVENT PAS être poussés.

## 5. Déployer sur Railway
- Sur Railway, connectez le dépôt GitHub créé.
- Configurez les variables d'environnement dans Railway (copiez le contenu de `library_api/.env` dans l'interface Railway > Variables).
- Railway détectera automatiquement le `Procfile` et lancera le serveur.

## 6. Tester le déploiement
- L'URL Railway sera du type : `https://biblioapp-production-xxxx.up.railway.app`
- Testez l'API avec `/` ou `/api/books`.

## 7. Mettre à jour l'URL de l'API dans Flutter
- Modifiez `lib/services/api_service.dart` pour pointer vers l'URL Railway en production.

---

**Pour toute erreur, consultez les guides EXACT_COMMANDS.md et CHECKLIST_7_STEPS.md.**
