
/**
 * Serveur principal - API Bibliothèque
 * -------------------------------------
 * - Prêt pour déploiement Railway (cloud)
 * - Utilise .env pour toutes les variables sensibles
 * - NODE_ENV=production pour Railway
 * - PORT géré automatiquement (process.env.PORT)
 * - Sécurité : JWT_SECRET à personnaliser !
 *
 * Pour lancer en local : npm start
 * Pour Railway : déploiement automatique avec Procfile
 */

// Point d'entrée de l'API
// Configure Express, les routes, et les middlewares

require("dotenv").config();
const express = require("express");
const cors = require("cors");
const path = require('path');
const dbPool = require("./config/db");

const app = express();
const PORT = process.env.PORT || 3000;

// MIDDLEWARES
app.use(cors({
  origin: true,  // Accepte toutes les origines (développement)
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));
app.use(express.json());

// Servir les fichiers uploadés (PDF)
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Middleware de logging
app.use((req, res, next) => {
  console.log(`📌 ${new Date().toISOString()} - ${req.method} ${req.path}`);
  next();
});

// ROUTES
app.use("/api/auth", require("./routes/auth"));
app.use("/api/books", require("./routes/books"));
app.use("/api/loans", require("./routes/loans"));
app.use("/api/statistics", require("./routes/statistics"));
app.use("/api/isbn", require("./routes/isbn"));
app.use("/api/admin", require("./routes/admin"));

// Health check
app.get("/", (req, res) => {
  res.json({ message: "✅ API Bibliothèque - Serveur actif" });
});

// Gestion des routes non trouvées
app.use((req, res) => {
  res.status(404).json({ error: "Route non trouvée" });
});

// Gestion des erreurs globales
app.use((err, req, res, next) => {
  console.error("❌ Erreur serveur:", err.message);
  res.status(500).json({ error: "Erreur serveur interne" });
});


// DÉMARRAGE DU SERVEUR
app.listen(PORT, () => {
  const env = process.env.NODE_ENV || 'development';
  console.log(`\n${"=".repeat(50)}`);
  console.log(`🚀 Serveur lancé sur http://localhost:${PORT}`);
  console.log(`🌐 Environnement: ${env}`);
  if (env === 'production') {
    console.log('⚠️  Mode production activé (Railway)');
  } else {
    console.log('💡 Mode développement (local)');
  }
  console.log(`📡 Routes disponibles:`);
  console.log(`   - POST   /api/auth/register`);
  console.log(`   - POST   /api/auth/login`);
  console.log(`   - POST   /api/auth/logout`);
  console.log(`   - GET    /api/books`);
  console.log(`   - POST   /api/books`);
  console.log(`   - GET    /api/books/:id`);
  console.log(`   - PUT    /api/books/:id`);
  console.log(`   - DELETE /api/books/:id`);
  console.log(`   - GET    /api/loans`);
  console.log(`   - POST   /api/loans`);
  console.log(`   - GET    /api/loans/:id`);
  console.log(`   - PUT    /api/loans/:id/return`);
  console.log(`   - DELETE /api/loans/:id`);
  console.log(`   - GET    /api/statistics`);
  console.log(`   - GET    /api/isbn/search/:isbn`);
  console.log(`${"=".repeat(50)}\n`);
});

module.exports = app;
