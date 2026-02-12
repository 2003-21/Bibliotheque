// Script qui extrait et importe uniquement le schéma biblioapp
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

async function extractAndImport() {
  let connection;
  try {
    console.log('╔════════════════════════════════════════════════════╗');
    console.log('║  🚀 IMPORT RAILWAY - Extraction Biblioapp        ║');
    console.log('╚════════════════════════════════════════════════════╝\n');

    console.log('🔌 Connexion à Railway...');
    connection = await mysql.createConnection(config);
    console.log('✅ Connecté!\n');

    // Nettoyer
    console.log('🧹 Suppression des anciennes tables...');
    await connection.query('SET FOREIGN_KEY_CHECKS = 0');
    const [tables] = await connection.query('SHOW TABLES');
    for (const table of tables) {
      const tableName = Object.values(table)[0];
      await connection.query(`DROP TABLE IF EXISTS \`${tableName}\``);
    }
    await connection.query('SET FOREIGN_KEY_CHECKS = 1');
    console.log('✅ Base nettoyée!\n');

    // Lire le fichier complet
    console.log('📂 Lecture du fichier...');
    let sqlContent = fs.readFileSync('C:\\xampp\\mysql\\bin\\127_0_0_1.sql', 'utf8');
    
    // Nettoyer BOM
    if (sqlContent.charCodeAt(0) === 0xFEFF) {
      sqlContent = sqlContent.slice(1);
    }

    // Extraire uniquement le schéma biblioapp_db
    console.log('🔍 Extraction du schéma biblioapp_db...\n');
    
    const lines = sqlContent.split('\n');
    let inBiblioapp = false;
    let extractedSQL = [];
    let tableCount = 0;
    const biblioappTables = new Set(['users', 'books', 'categories', 'loans']);

    for (let i = 0; i < lines.length; i++) {
      const line = lines[i];
      
      // Début de biblioapp_db
      if (line.includes('CREATE DATABASE') && line.includes('biblioapp_db')) {
        inBiblioapp = true;
        continue;
      }
      if (line.includes('USE `biblioapp_db`')) {
        inBiblioapp = true;
        continue;
      }
      
      // Fin de biblioapp_db (quand une autre base commence)
      if (inBiblioapp && line.includes('USE `') && !line.includes('biblioapp_db')) {
        inBiblioapp = false;
        break;
      }
      
      // Ajouter les lignes du schéma biblioapp
      if (inBiblioapp) {
        // Vérifier si c'est une table biblioapp
        let isTableBiblioapp = false;
        for (const bibTable of biblioappTables) {
          if (line.includes(`\`${bibTable}\``)) {
            isTableBiblioapp = true;
            if (line.includes('CREATE TABLE')) {
              tableCount++;
              console.log(`  ✓ Table: ${bibTable}`);
            }
            break;
          }
        }
        
        if (isTableBiblioapp || line.trim().startsWith('--') || line.trim() === '') {
          extractedSQL.push(line);
        }
      }
    }

    const cleanedSQL = extractedSQL.join('\n');
    console.log(`\n✅ Extraction: ${tableCount} tables trouvées`);
    console.log(`   Taille: ${(cleanedSQL.length / 1024).toFixed(2)} KB\n`);

    // Importer
    console.log('⏳ Import en cours...\n');
    const startTime = Date.now();
    
    await connection.query(cleanedSQL);
    
    const duration = ((Date.now() - startTime) / 1000).toFixed(2);
    console.log(`✅ Import complété en ${duration}s\n`);
    
    // Vérification finale
    console.log('━'.repeat(60));
    console.log('✨ RÉSULTAT');
    console.log('━'.repeat(60) + '\n');
    
    const [finalTables] = await connection.query('SHOW TABLES');
    let totalRows = 0;
    
    console.log('Tables dans Railway:\n');
    for (const table of finalTables) {
      const tableName = Object.values(table)[0];
      const [result] = await connection.query(`SELECT COUNT(*) as cnt FROM \`${tableName}\``);
      const rowCount = result[0].cnt;
      totalRows += rowCount;
      console.log(`  ✓ ${tableName.padEnd(20)} ${String(rowCount).padStart(6)} lignes`);
    }

    console.log(`\n  Total: ${finalTables.length} tables, ${totalRows} lignes`);
    console.log(`\n✅ Votre base est en ligne sur Railway! 🎉\n`);

  } catch (error) {
    console.error('\n❌ ERREUR:', error.message.substring(0, 150));
    process.exit(1);
  } finally {
    if (connection) {
      await connection.end();
    }
  }
}

extractAndImport().catch(console.error);
