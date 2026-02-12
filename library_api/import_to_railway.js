// Script pour importer votre SQL sur Railway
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
    console.log('✅ Connecté à Railway!');

    // Lire le fichier SQL
    const sqlFilePath = 'C:\\xampp\\mysql\\bin\\127_0_0_1.sql';
    console.log(`\n📂 Lecture du fichier: ${sqlFilePath}`);
    
    if (!fs.existsSync(sqlFilePath)) {
      throw new Error(`Fichier non trouvé: ${sqlFilePath}`);
    }

    const sqlContent = fs.readFileSync(sqlFilePath, 'utf8');
    console.log(`✅ Fichier chargé (${sqlContent.length} caractères)`);

    // Exécuter le SQL
    console.log('\n⏳ Import en cours... cela peut prendre quelques secondes');
    const startTime = Date.now();
    
    const result = await connection.query(sqlContent);
    
    const duration = ((Date.now() - startTime) / 1000).toFixed(2);
    console.log(`\n✅ SUCCÈS! Import complété en ${duration}s`);
    
    // Vérifier les tables
    console.log('\n📊 Tables importées:');
    const [tables] = await connection.query('SHOW TABLES');
    tables.forEach(table => {
      const tableName = Object.values(table)[0];
      console.log(`   ✓ ${tableName}`);
    });

    console.log(`\n✨ Total: ${tables.length} tables importées`);

  } catch (error) {
    console.error('\n❌ ERREUR:', error.message);
    if (error.code) {
      console.error(`Code d'erreur: ${error.code}`);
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
console.log('║  Import SQL vers Railway              ║');
console.log('╚════════════════════════════════════════╝\n');

importSQL();
