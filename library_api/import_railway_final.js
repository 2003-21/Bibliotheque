// Script robuste pour importer avec gestion des erreurs
const mysql = require('mysql2/promise');
const fs = require('fs');

const config = {
  host: 'crossover.proxy.rlwy.net',
  port: 21806,
  user: 'root',
  password: 'uaevgGgPoolyxXrRkhfOblYGSRvhHdwO',
  database: 'railway',
  multipleStatements: true,
  waitForConnections: true,
  connectionLimit: 1,
  queueLimit: 0,
};

async function cleanDatabase(connection) {
  try {
    console.log('🧹 Nettoyage de la base de données...');
    
    // Désactiver les clés étrangères
    await connection.query('SET FOREIGN_KEY_CHECKS = 0');
    
    // Récupérer les tables
    const [tables] = await connection.query('SHOW TABLES');
    
    if (tables.length > 0) {
      console.log(`   Suppression de ${tables.length} tables...`);
      
      // Supprimer avec gestion d'erreurs pour chaque table
      for (const table of tables) {
        const tableName = Object.values(table)[0];
        try {
          await connection.query(`DROP TABLE IF EXISTS \`${tableName}\``);
          console.log(`   ✓ ${tableName}`);
        } catch (error) {
          console.log(`   ⚠️  Erreur en supprimant ${tableName}: ${error.message}`);
        }
      }
    }
    
    // Réactiver les clés étrangères
    await connection.query('SET FOREIGN_KEY_CHECKS = 1');
    console.log('✅ Base de données nettoyée!\n');
  } catch (error) {
    console.log(`⚠️  Erreur lors du nettoyage: ${error.message}`);
    console.log('   Continuant avec l\'import...\n');
  }
}

async function importSQL() {
  let connection;
  try {
    console.log('╔════════════════════════════════════════╗');
    console.log('║  Import SQL vers Railway              ║');
    console.log('╚════════════════════════════════════════╝\n');

    console.log('🔌 Connexion à Railway...');
    connection = await mysql.createConnection(config);
    console.log('✅ Connecté à Railway!\n');

    // Nettoyer la base
    await cleanDatabase(connection);

    // Lire le fichier SQL
    const sqlFilePath = 'C:\\xampp\\mysql\\bin\\127_0_0_1.sql';
    console.log(`📂 Lecture du fichier...\n   ${sqlFilePath}`);
    
    if (!fs.existsSync(sqlFilePath)) {
      throw new Error(`Fichier non trouvé: ${sqlFilePath}`);
    }

    let sqlContent = fs.readFileSync(sqlFilePath, 'utf8');
    
    // Nettoyer les commentaires UTF-8 BOM si présents
    if (sqlContent.charCodeAt(0) === 0xFEFF) {
      sqlContent = sqlContent.slice(1);
    }
    
    console.log(`✅ Fichier chargé (${(sqlContent.length / 1024).toFixed(2)} KB)`);
    console.log(`   Nombre de caractères: ${sqlContent.length}\n`);

    // Exécuter le SQL
    console.log('⏳ Import en cours...');
    console.log('   (Cela peut prendre quelques secondes...)\n');
    
    const startTime = Date.now();
    
    // Exécuter en une seule requête pour préserver les transactions
    const results = await connection.query(sqlContent);
    
    const duration = ((Date.now() - startTime) / 1000).toFixed(2);
    
    console.log(`✅ Import complété en ${duration}s\n`);
    
    // Vérifier les tables importées
    console.log('📊 Vérification des tables importées...\n');
    const [tables] = await connection.query('SHOW TABLES');
    
    if (tables.length === 0) {
      console.log('⚠️  Aucune table trouvée après l\'import');
      return;
    }

    let totalRows = 0;
    console.log('Tables:');
    
    for (const table of tables) {
      const tableName = Object.values(table)[0];
      try {
        const [countResult] = await connection.query(`SELECT COUNT(*) as cnt FROM \`${tableName}\``);
        const rowCount = countResult[0].cnt;
        totalRows += rowCount;
        const rowText = rowCount === 1 ? 'ligne' : 'lignes';
        console.log(`   ✓ ${tableName.padEnd(25)} ${String(rowCount).padStart(6)} ${rowText}`);
      } catch (error) {
        console.log(`   ⚠️  ${tableName.padEnd(25)} (erreur de comptage)`);
      }
    }

    console.log('\n' + '═'.repeat(50));
    console.log('✨ RÉSUMÉ DU SUCCÈS:');
    console.log('═'.repeat(50));
    console.log(`   ✓ ${tables.length} tables importées`);
    console.log(`   ✓ ${totalRows} lignes de données`);
    console.log(`   ✓ Base: railway`);
    console.log(`   ✓ Host: crossover.proxy.rlwy.net:21806`);
    console.log('═'.repeat(50));
    console.log('\n✅ Votre base de données est EN LIGNE sur Railway! 🚀\n');

    console.log('📋 Prochaines étapes:');
    console.log('   1. Mettez à jour library_api/.env avec:');
    console.log('      DB_HOST=crossover.proxy.rlwy.net');
    console.log('      DB_PORT=21806');
    console.log('      DB_USER=root');
    console.log('      DB_PASSWORD=uaevgGgPoolyxXrRkhfOblYGSRvhHdwO');
    console.log('      DB_NAME=railway');
    console.log('   2. Déployez votre API Node.js sur Railway');
    console.log('   3. Mettez à jour Flutter avec la nouvelle URL API');

  } catch (error) {
    console.error('\n❌ ERREUR LORS DE L\'IMPORT:', error.message);
    if (error.code) {
      console.error(`   Code d'erreur: ${error.code}`);
    }
    if (error.sqlMessage) {
      console.error(`   Message SQL: ${error.sqlMessage}`);
    }
    if (error.sql) {
      console.error(`   Requête: ${error.sql.substring(0, 100)}...`);
    }
    console.error('\n💡 Conseil: Vérifiez que votre fichier SQL est valide');
    process.exit(1);
  } finally {
    if (connection) {
      try {
        await connection.end();
      } catch (error) {
        // Ignorer les erreurs de fermeture
      }
    }
  }
}

// Exécuter
importSQL().catch(error => {
  console.error('Erreur fatale:', error);
  process.exit(1);
});
