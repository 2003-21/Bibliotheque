// Script qui modifie le SQL pour utiliser CREATE TABLE IF NOT EXISTS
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
    console.log('║  Import SQL vers Railway (Mode Fusion)║');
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
    
    // Nettoyer les BOM UTF-8
    if (sqlContent.charCodeAt(0) === 0xFEFF) {
      sqlContent = sqlContent.slice(1);
    }
    
    console.log(`✅ Fichier chargé (${(sqlContent.length / 1024).toFixed(2)} KB)\n`);

    // Modifier les CREATE TABLE en CREATE TABLE IF NOT EXISTS
    console.log('🔧 Préparation du SQL...');
    const modifiedSQL = sqlContent.replace(/CREATE TABLE `/g, 'CREATE TABLE IF NOT EXISTS `');
    
    // Aussi remplacer les variantes
    const modifiedSQL2 = modifiedSQL.replace(/CREATE TABLE `/g, 'CREATE TABLE IF NOT EXISTS `');
    
    console.log('✅ SQL préparé\n');

    // Vérifier les tables actuelles
    console.log('📊 Tables actuelles dans Railway:');
    const [currentTables] = await connection.query('SHOW TABLES');
    
    if (currentTables.length > 0) {
      console.log(`   ${currentTables.length} tables trouvées:`);
      currentTables.forEach(table => {
        const tableName = Object.values(table)[0];
        console.log(`   • ${tableName}`);
      });
    } else {
      console.log('   Aucune table (base vide)');
    }
    console.log('');

    // Exécuter le SQL modifié
    console.log('⏳ Import en cours...');
    const startTime = Date.now();
    
    await connection.query(modifiedSQL2);
    
    const duration = ((Date.now() - startTime) / 1000).toFixed(2);
    console.log(`✅ Import complété en ${duration}s\n`);
    
    // Stats finales
    console.log('📊 Vérification des tables importées...\n');
    const [tables] = await connection.query('SHOW TABLES');
    
    let totalRows = 0;
    console.log('Tables:');
    
    for (const table of tables) {
      const tableName = Object.values(table)[0];
      try {
        const [countResult] = await connection.query(`SELECT COUNT(*) as cnt FROM \`${tableName}\``);
        const rowCount = countResult[0].cnt;
        totalRows += rowCount;
        console.log(`   ✓ ${tableName.padEnd(25)} ${String(rowCount).padStart(6)} lignes`);
      } catch (error) {
        console.log(`   ⚠️  ${tableName.padEnd(25)} (erreur)`);
      }
    }

    console.log('\n' + '═'.repeat(50));
    console.log('✨ SUCCÈS - RÉSUMÉ:');
    console.log('═'.repeat(50));
    console.log(`   ✓ ${tables.length} tables dans la base`);
    console.log(`   ✓ ${totalRows} lignes de données importées`);
    console.log(`   ✓ Base: railway`);
    console.log(`   ✓ Host: crossover.proxy.rlwy.net:21806`);
    console.log('═'.repeat(50));
    console.log('\n✅ Votre base de données est EN LIGNE sur Railway! 🚀\n');

    console.log('📋 Configuration à utiliser dans votre projet:');
    console.log('   DB_HOST=crossover.proxy.rlwy.net');
    console.log('   DB_PORT=21806');
    console.log('   DB_USER=root');
    console.log('   DB_PASSWORD=uaevgGgPoolyxXrRkhfOblYGSRvhHdwO');
    console.log('   DB_NAME=railway');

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
