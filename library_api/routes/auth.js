// Routes d'authentification - Register, Login, Logout
// Utilise JWT pour les tokens et bcrypt pour les mots de passe

const express = require("express");
const router = express.Router();
const dbPool = require("../config/db");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");

const JWT_SECRET = process.env.JWT_SECRET || "secret_key_123";
const SALT_ROUNDS = 10;

// REGISTER - Créer un nouvel utilisateur
router.post("/register", async (req, res) => {
  try {
    const { username, email, password } = req.body;

    // Validation
    if (!username || !email || !password) {
      return res.status(400).json({ error: "Tous les champs sont obligatoires" });
    }

    const conn = await dbPool.getConnection();

    // Vérifier si l'utilisateur existe déjà
    const [users] = await conn.query("SELECT id FROM users WHERE email = ?", [email]);
    if (users.length > 0) {
      conn.release();
      return res.status(409).json({ error: "Email déjà utilisé" });
    }

    // Hash du mot de passe
    const hashedPassword = await bcrypt.hash(password, SALT_ROUNDS);

    // Créer l'utilisateur
    await conn.query(
      "INSERT INTO users (username, email, password_hash) VALUES (?, ?, ?)",
      [username, email, hashedPassword]
    );

    conn.release();

    console.log(`✅ Nouvel utilisateur créé: ${email}`);
    res.status(201).json({ message: "Utilisateur créé avec succès" });

  } catch (err) {
    console.error("❌ Erreur register:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

// LOGIN - Authentifier un utilisateur
router.post("/login", async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ error: "Email et mot de passe requis" });
    }

    const conn = await dbPool.getConnection();

    // Récupérer l'utilisateur
    const [users] = await conn.query("SELECT * FROM users WHERE email = ?", [email]);

    if (users.length === 0) {
      conn.release();
      return res.status(401).json({ error: "Email ou mot de passe incorrect" });
    }

    const user = users[0];

    // Vérifier le mot de passe
    const validPassword = await bcrypt.compare(password, user.password_hash);
    if (!validPassword) {
      conn.release();
      return res.status(401).json({ error: "Email ou mot de passe incorrect" });
    }

    // Générer le JWT (inclure le rôle)
    const token = jwt.sign(
      { id: user.id, email: user.email, username: user.username, role: user.role || 'user' },
      JWT_SECRET,
      { expiresIn: "7d" }
    );

    conn.release();

    console.log(`✅ Connexion: ${email}`);
    res.json({
      token,
      user: {
        id: user.id,
        username: user.username,
        email: user.email,
        role: user.role || 'user',
      },
    });

  } catch (err) {
    console.error("❌ Erreur login:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

// LOGOUT (optionnel - le client supprime juste le token)
router.post("/logout", (req, res) => {
  console.log("🚪 Déconnexion utilisateur");
  res.json({ message: "Déconnecté" });
});

module.exports = router;
