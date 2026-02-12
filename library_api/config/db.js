// Database configuration - MySQL pool pour connexions réutilisables
// Utilise mysql2/promise pour les async/await

const mysql = require("mysql2/promise");

const dbPool = mysql.createPool({
  host: process.env.DB_HOST || "localhost",
  user: process.env.DB_USER || "root",
  password: process.env.DB_PASSWORD || "",
  database: process.env.DB_NAME || "biblioapp_db",
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  enableKeepAlive: true,
  keepAliveInitialDelayMs: 0,
});

// Test connexion au démarrage
dbPool.getConnection()
  .then(conn => {
    console.log("✅ Connexion MySQL établie");
    conn.release();
  })
  .catch(err => {
    console.error("❌ Erreur MySQL:", err.message);
  });

module.exports = dbPool;
