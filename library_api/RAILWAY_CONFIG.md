# Configuration Railway pour Bibliothèque API

## Structure du déploiement

```
Votre projet GitHub
  ├── library_api/
  │   ├── server.js           (Application principale)
  │   ├── package.json        (Dépendances)
  │   ├── .env.example        (Variables d'exemple)
  │   ├── config/db.js        (Connexion MySQL)
  │   └── routes/             (API endpoints)
  └── README.md
```

## Configuration automatique Railway

Railway détecte automatiquement :
- **Node.js** : Via package.json
- **Port** : Variable railway `$PORT` (Utilisée dans server.js)
- **Commande de démarrage** : `npm start` → `node server.js`

## Variables d'environnement à ajouter

Dans le dashboard Railway, allez sur le service Node.js et ajoutez :

```env
NODE_ENV=production
JWT_SECRET=your-secure-secret-key-here
CORS_ORIGIN=https://votre-domaine-flutter.com

# Ces variables viendront automatiquement du service MySQL :
DB_HOST=${{MYSQLHOST}}
DB_PORT=${{MYSQLPORT}}
DB_USER=${{MYSQLUSER}}
DB_PASSWORD=${{MYSQLPASSWORD}}
DB_NAME=${{MYSQLDATABASE}}
```

## Déploiement pas à pas

1. **Pousser le code sur GitHub** :
   ```bash
   cd c:\Users\HP\biblioapp
   git add .
   git commit -m "Ajout configuration Railway"
   git push
   ```

2. **Créer le projet Railway** :
   - Allez sur railway.app
   - Créez un nouveau projet
   - Cliquez "+ Add → GitHub Repo"
   - Sélectionnez votre dépôt

3. **Ajouter le service MySQL** :
   - Cliquez "+ Add" dans Railway
   - Sélectionnez "MySQL"
   - Railway créera automatiquement la base

4. **Configurer les variables** :
   - Sélectionnez le service Node.js
   - Onglet "Variables"
   - Ajoutez les variables ci-dessus

5. **Déployer** :
   - Le déploiement commence automatiquement
   - Attendez la validation

## Vérifier que tout fonctionne

```bash
# Une fois déployé, testez votre API :
curl https://votre-url-railway.app/
# Devrait retourner : {"message":"✅ API Bibliothèque - Serveur actif"}

# Tester une route authentifiée :
curl https://votre-url-railway.app/api/books
```

## Lier le service MySQL

Railway crée une liaison automatique entre Node.js et MySQL. Vous verrez les variables `$MYSQL...` disponibles.

Si ce n'est pas automatique :
1. Sélectionnez le service Node.js
2. Onglet "Variables"
3. Cliquez "Connect" et sélectionnez le service MySQL

## Problèmes courants

### Erreur "Connection refused"
- **Cause** : Le service MySQL n'est pas créé ou la liaison est manquante
- **Solution** : Créez le service MySQL et reliez-le au Node.js

### Erreur "ECONNREFUSED 127.0.0.1:3306"
- **Cause** : Utilisation de `localhost` au lieu du hostname Railway
- **Solution** : Utilisez `${{MYSQLHOST}}` dans les variables

### Application crash au démarrage
- Peut être normal si les migrations n'existent pas
- Le statut changera à "Running" quand prêt
- Consultez les logs pour les détails

## Domaine personnalisé

Pour ajouter votre domaine à Railway :
1. Sélectionnez l'application Node.js
2. Onglet "Settings"
3. "Custom Domain"
4. Entrez votre domaine
5. Mettez à jour les DNS chez votre registraire

## Documentation utile

- [Railway Docs](https://docs.railway.app/)
- [MySQL sur Railway](https://docs.railway.app/guides/databases)
- [Environment Variables Railway](https://docs.railway.app/guides/variables)
