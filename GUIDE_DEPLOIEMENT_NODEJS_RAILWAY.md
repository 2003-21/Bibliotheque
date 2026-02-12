# Déployer le backend Node.js (API) sur Railway

1. **Connectez-vous à Railway**
   - Allez sur https://railway.app/dashboard
   - Connectez-vous à votre compte

2. **Créez un nouveau service Node.js**
   - Cliquez sur « New Project » ou « New Service »
   - Choisissez « Deploy from GitHub Repo »
   - Sélectionnez le dépôt GitHub où se trouve votre projet (celui qui contient le dossier `library_api`)

3. **Configurez le service**
   - Railway va détecter automatiquement le backend Node.js grâce au `package.json` et au `Procfile`
   - Si demandé, choisissez le dossier `library_api` comme racine du service

4. **Ajoutez les variables d’environnement**
   - Dans Railway, allez dans l’onglet « Variables » du service Node.js
   - Copiez-collez le contenu de `library_api/.env` (sauf les commentaires)
   - Cliquez sur « Save »

5. **Lancez le déploiement**
   - Railway va installer les dépendances et démarrer le serveur
   - Attendez que le statut soit « Deployed » ou « Success »

6. **Récupérez l’URL publique**
   - Dans l’onglet « Domains » ou en haut de la page du service, copiez l’URL (ex : https://votre-projet.up.railway.app)

7. **Communiquez-moi cette URL**
   - Je mettrai à jour le code Flutter pour pointer vers cette API en ligne

---

Si vous avez une erreur ou un doute à une étape, dites-le-moi et je vous guide en détail !