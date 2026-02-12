// Script FINAL pour importer le fichier nettoyé
const mysql = require('mysql2/promise');
const fs = require('fs');

const config = {
  host: 'crossover.proxy.rlwy.net',
  port: 21806,
  user: 'root',
  password: 'uaevgGgPoolyxXrRkhfOblYGSRvhHdwO',
  database: 'railway',
  multipleStatements: true,
};

async function importSQL() {
  let connection;
  try {
    console.log('╔════════════════════════════════════════════════════╗');
    console.log('║  🚀 IMPORT FINAL - Base de données Railway       ║');
    console.log('╚════════════════════════════════════════════════════╝\n');

    console.log('🔌 Connexion à Railway...');
    connection = await mysql.createConnection(config);
    console.log('✅ Connecté à Railway!\n');

    // Lire le fichier SQL nettoyé
    const sqlFile = 'C:\\Users\\HP\\biblioapp\\library_api\\127_0_0_1_clean.sql';
    
    if (!fs.existsSync(sqlFile)) {
      console.log('⚠️  Fichier nettoyé non trouvé, utilisation du fichier original...');
      var useFile = 'C:\\xampp\\mysql\\bin\\127_0_0_1.sql';
    } else {
      var useFile = sqlFile;
      console.log('📂 Fichier nettoyé trouvé!');
    }
    
    console.log(`📂 Lecture du fichier: ${useFile}`);
    let sqlContent = fs.readFileSync(useFile, 'utf8');
    
    // Nettoyer BOM
    if (sqlContent.charCodeAt(0) === 0xFEFF) {
      sqlContent = sqlContent.slice(1);
    }
    
    // Remplacer le nom de la base
    sqlContent = sqlContent.replace(/CREATE DATABASE.*biblioapp_db/i, 'CREATE DATABASE IF NOT EXISTS railway');
    sqlContent = sqlContent.replace(/USE `biblioapp_db`;/i,  'USE railway;');
    
    console.log(`✅ Fichier chargé (${(sqlContent.length / 1024).toFixed(2)} KB)\n`);

    // Exécuter
    console.log('⏳ Import en cours...\n');
    const startTime = Date.now();
    
    const results = await connection.query(sqlContent);
    
    const duration = ((Date.now() - startTime) / 1000).toFixed(2);
    console.log(`✅ Import complété en ${duration}s\n`);
    
    // Vérification
    console.log('━'.repeat(60));
    console.log('📊 VÉRIFICATION DES TABLES');
    console.log('━'.repeat(60) + '\n');
    
    const [tables] = await connection.query('SHOW TABLES');
    
    let totalRows = 0;
    
    for (const table of tables) {
      const tableName = Object.values(table)[0];
      try {
        const [countResult] = await connection.query(`SELECT COUNT(*) as cnt FROM \`${tableName}\``);
        const rowCount = countResult[0].cnt;
        totalRows += rowCount;
        const rowText = rowCount === 1 ? 'ligne' : 'lignes';
        console.log(`  ✓ ${tableName.padEnd(20)} ${String(rowCount).padStart(6)} ${rowText}`);
      } catch (err) {
        console.log(`  ⚠️  ${tableName.padEnd(20)} (erreur de lecture)`);
      }
    }

    console.log('\n' + ''.repeat(60));
    console.log('✨ SUCCÈS COMPLET!');
    console.log(''.repeat(60));
    console.log(`\n  📊 Tables: ${tables.length}`);
    console.log(`  📝 Lignes: ${totalRows}`);
    console.log(`  🗄️  Base: railway`);
    console.log(`  🌐 Host: crossover.proxy.rlwy.net:21806`);
    console.log(`  👤 User: root`);
    console.log(`\n  Status: ✅ PRÊTE POUR LA PRODUCTION\n`);

    // Configuration récommandée
    console.log('━'.repeat(60));
    console.log('⚙️  CONFIGURATION POUR VOTRE PROJET');
    console.log('━'.repeat(60) + '\n');
    
    console.log('Mettez à jour: library_api/.env\n');
    console.log(`DB_HOST=crossover.proxy.rlwy.net`);
    console.log(`DB_PORT=21806`);
    console.log(`DB_USER=root`);
    console.log(`DB_PASSWORD=uaevgGgPoolyxXrRkhfOblYGSRvhHdwO`);
    console.log(`DB_NAME=railway`);
    console.log(`NODE_ENV=production`);
    console.log(`JWT_SECRET=your_secret_key_here\n`);

    // Prochaines étapes
    console.log('━'.repeat(60));
    console.log('🚀 PROCHAINES ÉTAPES');
    console.log('━'.repeat(60) + '\n');
    
    console.log(`1. ✅ Base de données en ligne sur Railway`);
    console.log(`2. 📝 Mettez à jour library_api/.env`);
    console.log(`3. 🔧 Déployez votre serveur Node.js sur Railway`);
    console.log(`4. 📱 Mettez à jour Flutter avec l'URL API Railway`);
    console.log(`5. ✨ Testez votre application complète\n`);

  } catch (error) {
    console.error('\n❌ ERREUR:', error.message);
    console.error(`Code: ${error.code || 'N/A'}`);
    if (error.sqlMessage) {
      console.error(`Détail: ${error.sqlMessage}`);
    }
    process.exit(1);
  } finally {
    if (connection) {
      await connection.end();
    }
  }
}

importSQL().catch(console.error);
