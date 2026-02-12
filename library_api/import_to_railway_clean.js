// Script pour importer avec nettoyage d'abord
const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');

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
    console.log('🔌 Connexion à Railway...');
    connection = await mysql.createConnection(config);
    console.log('✅ Connecté!\n');

    // Vérifier les tables existantes
    console.log('📊 Vérification des tables existantes...');
    const [existingTables] = await connection.query('SHOW TABLES');
    
    if (existingTables.length > 0) {
      console.log(`\nℹ️  ${existingTables.length} tables trouvées:\n`);
      existingTables.forEach(table => {
        const tableName = Object.values(table)[0];
        console.log(`   • ${tableName}`);
      });
      
      console.log('\n⚠️  Suppression des tables existantes...');
      
      // Désactiver les clés étrangères
      await connection.query('SET FOREIGN_KEY_CHECKS = 0');
      
      // Supprimer les tables une à une
      for (const table of existingTables) {
        const tableName = Object.values(table)[0];
        await connection.query(`DROP TABLE IF EXISTS ${tableName}`);
        console.log(`   ✓ ${tableName} supprimée`);
      }
      
      // Réactiver les clés étrangères
      await connection.query('SET FOREIGN_KEY_CHECKS = 1');
      console.log('\n✅ Base de données nettoyée!\n');
    }

    // Lire le fichier SQL
    const sqlFilePath = 'C:\\xampp\\mysql\\bin\\127_0_0_1.sql';
    console.log(`📂 Lecture du fichier: ${sqlFilePath}`);
    
    if (!fs.existsSync(sqlFilePath)) {
      throw new Error(`Fichier non trouvé: ${sqlFilePath}`);
    }

    const sqlContent = fs.readFileSync(sqlFilePath, 'utf8');
    console.log(`✅ Fichier chargé (${(sqlContent.length / 1024).toFixed(2)} KB)\n`);

    // Exécuter le SQL
    console.log('⏳ Import en cours... cela peut prendre quelques secondes');
    const startTime = Date.now();
    
    await connection.query(sqlContent);
    
    const duration = ((Date.now() - startTime) / 1000).toFixed(2);
    console.log(`✅ Import complété en ${duration}s\n`);
    
    // Vérifier les tables importées
    console.log('📊 Tables importées:');
    const [tables] = await connection.query('SHOW TABLES');
    
    let totalRows = 0;
    for (const table of tables) {
      const tableName = Object.values(table)[0];
      const [countResult] = await connection.query(`SELECT COUNT(*) as cnt FROM ${tableName}`);
      const rowCount = countResult[0].cnt;
      totalRows += rowCount;
      console.log(`   ✓ ${tableName.padEnd(20)} (${rowCount} lignes)`);
    }

    console.log(`\n✨ RÉSUMÉ:`);
    console.log(`   • ${tables.length} tables importées`);
    console.log(`   • ${totalRows} lignes de données`);
    console.log(`\n✅ Votre base de données est maintenant en ligne sur Railway! 🚀`);

  } catch (error) {
    console.error('\n❌ ERREUR:', error.message);
    if (error.code) {
      console.error(`Code d'erreur: ${error.code}`);
    }
    if (error.sqlMessage) {
      console.error(`Message SQL: ${error.sqlMessage}`);
    }
    process.exit(1);
  } finally {
    if (connection) {
      await connection.end();
      console.log('\n🔌 Connexion fermée');
    }
  }
}

console.log('╔════════════════════════════════════════╗');
console.log('║  Import SQL vers Railway (v2)        ║');
console.log('║  Nettoyage + Import complet          ║');
console.log('╚════════════════════════════════════════╝\n');

importSQL();
