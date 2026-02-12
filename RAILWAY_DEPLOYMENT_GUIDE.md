# 🚀 Guide : Importer votre Base de Données sur Railway

## Résumé des étapes

### 1️⃣ **Préparer votre fichier SQL**

Votre fichier `127_0_0_1.sql` contient vos données XAMPP. Avant l'import :

```sql
- Vérifiez qu'il commence par: CREATE DATABASE IF NOT EXISTS...
- Ou manuellement: USE [votre_base];
```

**Fichiers disponibles :**
- `database_init.sql` - Structure de base de l'application
- `127_0_0_1.sql` - Vos données XAMPP
- `migration.sql` - Guide de fusion

### 2️⃣ **Créer votre environnement Railway**

**A. Créer un projet Railway :**
1. Allez sur https://railway.app
2. Créez un compte GitHub
3. Cliquez "New Project" → "Create New"

**B. Ajouter une base MySQL :**
1. Cliquez "+ Add" dans votre projet
2. Sélectionnez "MySQL"
3. Attendez la création automatique

### 3️⃣ **Récupérer les identifiants**

Cliquez sur le service MySQL dans Railway :

```
Variables d'environnement à noter :
- MYSQLHOST = DB_HOST
- MYSQLPASSWORD = DB_PASSWORD  
- MYSQLUSER = DB_USER
- MYSQLDATABASE = DB_NAME
- MYSQLPORT = 3306 (généralement)
```

### 4️⃣ **Importer votre SQL**

#### Option A : **MySQL Workbench** (Recommandé pour Windows)

```
1. Téléchargez MySQL Workbench depuis mysql.com
2. Ouvrez Workbench
3. "Database" → "Manage Connections"
4. Cliquez "+", remplissez :
   - Hostname: <MYSQLHOST de Railway>
   - Port: 3306
   - Username: <MYSQLUSER>
   - Password: <MYSQLPASSWORD>
5. Testez la connexion ("Test Connection")
6. Créez la connexion
7. Double-cliquez pour vous connecter
8. Exécutez : CREATE DATABASE IF NOT EXISTS railway;
9. Fichier → "Open SQL Script" → Sélectionnez 127_0_0_1.sql
10. Exécutez (⚡ Ctrl+Shift+Enter)
```

#### Option B : **Ligne de commande** (Plus rapide)

```powershell
# 1. Ouvrez PowerShell
# 2. Installez mysql-client si nécessaire :
choco install mysql-client  # Si vous avez Chocolatey

# 3. Importez votre fichier :
mysql -h <MYSQLHOST> -P 3306 -u <MYSQLUSER> -p<MYSQLPASSWORD> < C:\chemin\vers\127_0_0_1.sql

# Exemple réel :
mysql -h saru.railway.internal -u root -pMotDePasse123 < C:\Users\HP\Downloads\127_0_0_1.sql
```

### 5️⃣ **Configurer votre serveur Node.js**

**Fichier `.env` déjà mis à jour :**
```
DB_HOST=<MYSQLHOST>
DB_USER=<MYSQLUSER>
DB_PASSWORD=<MYSQLPASSWORD>
DB_NAME=<MYSQLDATABASE>
```

Remplissez les valeurs Railway.

### 6️⃣ **Déployer votre API sur Railway**

**A. Pousser votre code sur GitHub :**
```bash
git add .
git commit -m "Railway deployment configuration"
git push
```

**B. Déployer sur Railway :**
1. Dans votre projet Railway
2. Cliquez "+ Add" → "GitHub Repo"
3. Sélectionnez votre répo `biblioapp`
4. Railway détectera automatiquement `package.json`
5. Les variables `.env` seront injectées automatiquement

### 7️⃣ **Vérifier que tout fonctionne**

```bash
# Testez votre API une fois déployée :
curl https://<votre-url-railway>.railway.app/

# Vous devriez voir :
# { "message": "✅ API Bibliothèque - Serveur actif" }
```

## ⚠️ **Pièges courants**

| Problème | Solution |
|----------|----------|
| Connection refused | Vérifiez votre MYSQLHOST (contient ".railway.internal") |
| Authentication failed | Vérifiez username et password Railway |
| Database not found | Créez manuellement avec : `CREATE DATABASE IF NOT EXISTS railway;` |
| Tables manquantes | Importez ensuite `database_init.sql` |

## 📝 **Checklist finale**

- [ ] Compte Railway créé
- [ ] Service MySQL créé dans Railway
- [ ] Identifiants Railway notés
- [ ] Fichier `127_0_0_1.sql` importé avec succès
- [ ] Tables vérifiées dans Railway
- [ ] Fichier `.env` rempli avec credentials Railway
- [ ] Code poussé sur GitHub
- [ ] Serveur Node.js déployé sur Railway
- [ ] Test API effectué avec succès
- [ ] URL de base Railway notée (pour Flutter)

## 🔗 **Mise à jour Flutter**

Une fois votre API déployée, mettez à jour l'URL dans votre Flutter App :

**File:** [lib/services/api_service.dart](../lib/services/api_service.dart)

```dart
// Remplacer l'URL :
const String BASE_URL = 'https://votre-url-railway.railway.app/api';
```

---

**Besoin d'aide ?** Consultez la [documentation Railway](https://docs.railway.app/) ou [documentation MySQL](https://dev.mysql.com/doc/)
