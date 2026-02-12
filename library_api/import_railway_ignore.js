// Script qui ignore les erreurs de doublons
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
    console.log('╔════════════════════════════════════════╗');
    console.log('║  Import SQL vers Railway              ║');
    console.log('║  Mode: Ignorer les doublons           ║');
    console.log('╚════════════════════════════════════════╝\n');

    console.log('🔌 Connexion à Railway...');
    connection = await mysql.createConnection(config);
    console.log('✅ Connecté à Railway!\n');

    // Lire le fichier SQL
    const sqlFilePath = 'C:\\xampp\\mysql\\bin\\127_0_0_1.sql';
    console.log(`📂 Lecture du fichier: ${sqlFilePath}`);
    
    if (!fs.existsSync(sqlFilePath)) {
      throw new Error(`Fichier non trouvé: ${sqlFilePath}`);
    }

    let sqlContent = fs.readFileSync(sqlFilePath, 'utf8');
    
    // Nettoyer UTF-8 BOM
    if (sqlContent.charCodeAt(0) === 0xFEFF) {
      sqlContent = sqlContent.slice(1);
    }
    
    console.log(`✅ Fichier chargé (${(sqlContent.length / 1024).toFixed(2)} KB)\n`);

    // Préparer le SQL
    console.log('🔧 Préparation du SQL...');
    
    // Remplacer CREATE TABLE par CREATE TABLE IF NOT EXISTS
    let modifiedSQL = sqlContent.replace(/CREATE TABLE `/g, 'CREATE TABLE IF NOT EXISTS `');
    // Remplacer INSERT par INSERT IGNORE
    modifiedSQL = modifiedSQL.replace(/INSERT INTO `/g, 'INSERT IGNORE INTO `');
    
    console.log('✅ SQL préparé (CREATE TABLE IF NOT EXISTS, INSERT IGNORE)\n');

    // Exécuter
    console.log('⏳ Import en cours...');
    console.log('   (Cela peut prendre quelques secondes...)\n');
    
    const startTime = Date.now();
    const results = await connection.query(modifiedSQL);
    const duration = ((Date.now() - startTime) / 1000).toFixed(2);
    
    console.log(`✅ Import complété en ${duration}s\n`);
    
    // Vérification
    console.log('📊 Vérification des résultats...\n');
    const [tables] = await connection.query('SHOW TABLES');
    
    let totalRows = 0;
    console.log('Tables importées:');
    
    for (const table of tables) {
      const tableName = Object.values(table)[0];
      try {
        const [countResult] = await connection.query(`SELECT COUNT(*) as cnt FROM \`${tableName}\``);
        const rowCount = countResult[0].cnt;
        totalRows += rowCount;
        console.log(`   ✓ ${tableName.padEnd(25)} ${String(rowCount).padStart(6)} lignes`);
      } catch (error) {
        console.log(`   ⚠️  ${tableName}`);
      }
    }

    console.log('\n' + '═'.repeat(60));
    console.log('✨ SUCCÈS! Votre base de données est en ligne!');
    console.log('═'.repeat(60));
    console.log(`\n   Tables: ${tables.length}`);
    console.log(`   Lignes: ${totalRows}`);
    console.log(`   Base: railway`);
    console.log(`   Host: crossover.proxy.rlwy.net:21806`);
    console.log(`   User: root`);
    console.log('\n   État: ✅ PRÊTE POUR LA PRODUCTION\n');

    console.log('📝 Mettez à jour votre fichier library_api/.env:');
    console.log(`   DB_HOST=crossover.proxy.rlwy.net`);
    console.log(`   DB_PORT=21806`);
    console.log(`   DB_USER=root`);
    console.log(`   DB_PASSWORD=uaevgGgPoolyxXrRkhfOblYGSRvhHdwO`);
    console.log(`   DB_NAME=railway`);
    console.log(`   NODE_ENV=production`);
    
    console.log('\n🚀 Prochaines étapes:');
    console.log('   1. Validez la configuration dans .env');
    console.log('   2. Déployez votre serveur Node.js sur Railway');
    console.log('   3. Mettez à jour l\'URL API dans Flutter');

  } catch (error) {
    console.error('\n❌ ERREUR:', error.message);
    if (error.code) {
      console.error(`Code d'erreur: ${error.code}`);
    }
    process.exit(1);
  } finally {
    if (connection) {
      await connection.end();
    }
  }
}

importSQL().catch(console.error);
