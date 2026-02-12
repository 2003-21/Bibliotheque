// Middleware JWT pour vérifier les tokens d'authentification
// Utilisé sur toutes les routes protégées

const jwt = require("jsonwebtoken");

const verifyToken = (req, res, next) => {
  const authHeader = req.headers.authorization;

  if (!authHeader) {
    return res.status(401).json({ error: "Token manquant" });
  }

  const token = authHeader.split(" ")[1];

  if (!token) {
    return res.status(401).json({ error: "Format token invalide" });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET || "secret_key_123");
    req.user = decoded;
    next();
  } catch (err) {
    return res.status(403).json({ error: "Token invalide ou expiré" });
  }
};

// Vérifie que l'utilisateur est admin
verifyToken.isAdmin = (req, res, next) => {
  if (!req.user) return res.status(401).json({ error: "Token manquant" });
  if (req.user.role && req.user.role === 'admin') return next();
  return res.status(403).json({ error: "Accès réservé aux administrateurs" });
};

// Vérifie que l'utilisateur est bibliothécaire ou admin
verifyToken.isLibrarianOrAdmin = (req, res, next) => {
  if (!req.user) return res.status(401).json({ error: "Token manquant" });
  if (req.user.role && (req.user.role === 'librarian' || req.user.role === 'admin')) return next();
  return res.status(403).json({ error: "Accès réservé aux bibliothécaires" });
};

module.exports = verifyToken;
