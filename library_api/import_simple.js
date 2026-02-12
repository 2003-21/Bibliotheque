// Script qui nettoie d'abord puis importe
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

async function dropAllTables(connection) {
  try {
    console.log('🧹 Suppression des tables existantes...\n');
    
    await connection.query('SET FOREIGN_KEY_CHECKS = 0');
    
    const [tables] = await connection.query('SHOW TABLES');
    
    for (const table of tables) {
      const tableName = Object.values(table)[0];
      await connection.query(`DROP TABLE \`${tableName}\``);
      console.log(`   ✓ ${tableName} supprimée`);
    }
    
    await connection.query('SET FOREIGN_KEY_CHECKS = 1');
    console.log('\n✅ Base vidée!\n');
  } catch (error) {
    console.log(`⚠️  Pas de tables à supprimer (OK): ${error.message.substring(0, 50)}...\n`);
  }
}

async function importSQL() {
  let connection;
  try {
    console.log('╔════════════════════════════════════════════════════╗');
    console.log('║  🚀 IMPORT SUR RAILWAY - Version Simple          ║');
    console.log('╚════════════════════════════════════════════════════╝\n');

    console.log('🔌 Connexion à Railway...');
    connection = await mysql.createConnection(config);
    console.log('✅ Connecté!\n');

    // Nettoyer d'abord
    await dropAllTables(connection);

    // Lire le fichier
    const sqlFile = 'C:\\xampp\\mysql\\bin\\127_0_0_1.sql';
    console.log(`📂 Lecture du fichier SQL...`);
    
    let sqlContent = fs.readFileSync(sqlFile, 'utf8');
    
    // Nettoyer BOM
    if (sqlContent.charCodeAt(0) === 0xFEFF) {
      sqlContent = sqlContent.slice(1);
    }
    
    // Simple: remplacer la création de base ET le USE
    sqlContent = sqlContent.replace(
      /CREATE DATABASE IF NOT EXISTS `biblioapp_db`[^;]*;/,
      ''
    );
    sqlContent = sqlContent.replace(
      /USE `biblioapp_db`;/,
      ''
    );
    
    console.log(`✅ Fichier chargé (${(sqlContent.length / 1024).toFixed(2)} KB)\n`);

    // Importer
    console.log('⏳ Import en cours...\n');
    const startTime = Date.now();
    
    await connection.query(sqlContent);
    
    const duration = ((Date.now() - startTime) / 1000).toFixed(2);
    console.log(`✅ Import terminé en ${duration}s\n`);
    
    // Résultat
    console.log('━'.repeat(60));
    console.log('✅ SUCCÈS!');
    console.log('━'.repeat(60) + '\n');
    
    const [tables] = await connection.query('SHOW TABLES');
    
    let totalRows = 0;
    console.log('Tables importées:\n');
    
    for (const table of tables) {
      const tableName = Object.values(table)[0];
      const [countResult] = await connection.query(`SELECT COUNT(*) as cnt FROM \`${tableName}\``);
      const rowCount = countResult[0].cnt;
      totalRows += rowCount;
      console.log(`  ✓ ${tableName.padEnd(20)} ${String(rowCount).padStart(6)} lignes`);
    }

    console.log(`\n  Total: ${tables.length} tables, ${totalRows} lignes\n`);

    console.log('📋 CONFIGURATION:\n');
    console.log('DB_HOST=crossover.proxy.rlwy.net');
    console.log('DB_PORT=21806');
    console.log('DB_USER=root');
    console.log('DB_PASSWORD=uaevgGgPoolyxXrRkhfOblYGSRvhHdwO');
    console.log('DB_NAME=railway');
    console.log('NODE_ENV=production');
    
    console.log('\n✨ Votre base est en ligne! 🚀\n');

  } catch (error) {
    console.error('\n❌ ERREUR:', error.message.substring(0, 150));
    process.exit(1);
  } finally {
    if (connection) {
      await connection.end();
    }
  }
}

importSQL().catch(console.error);
