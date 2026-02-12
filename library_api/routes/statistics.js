// Routes pour les statistiques
// Fournit des données d'analyse: total livres, emprunts, etc.

const express = require("express");
const router = express.Router();
const dbPool = require("../config/db");
const verifyToken = require("../middleware/auth");

// GET - Statistiques globales de l'utilisateur
router.get("/", verifyToken, async (req, res) => {
  try {
    const conn = await dbPool.getConnection();

    // Total de livres
    const [books] = await conn.query(
      "SELECT COUNT(*) as count FROM books WHERE user_id = ?",
      [req.user.id]
    );

    // Total d'emprunts actifs
    const [activeLoans] = await conn.query(
      "SELECT COUNT(*) as count FROM loans WHERE user_id = ? AND returned_at IS NULL",
      [req.user.id]
    );

    // Total d'emprunts retournés
    const [returnedLoans] = await conn.query(
      "SELECT COUNT(*) as count FROM loans WHERE user_id = ? AND returned_at IS NOT NULL",
      [req.user.id]
    );

    // Livres par statut
    const [statuses] = await conn.query(
      "SELECT status, COUNT(*) as count FROM books WHERE user_id = ? GROUP BY status",
      [req.user.id]
    );

    // Emprunts par mois (derniers 6 mois)
    const [monthlyLoans] = await conn.query(
      `SELECT 
        DATE_FORMAT(borrowed_at, '%Y-%m') as month,
        COUNT(*) as count
      FROM loans
      WHERE user_id = ? AND borrowed_at >= DATE_SUB(NOW(), INTERVAL 6 MONTH)
      GROUP BY DATE_FORMAT(borrowed_at, '%Y-%m')
      ORDER BY month DESC`,
      [req.user.id]
    );

    conn.release();

    res.json({
      totalBooks: books[0].count,
      activeLoans: activeLoans[0].count,
      returnedLoans: returnedLoans[0].count,
      booksByStatus: statuses,
      monthlyLoans,
    });

  } catch (err) {
    console.error("❌ Erreur GET statistics:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

// GET - Livres par catégorie
router.get("/by-category", verifyToken, async (req, res) => {
  try {
    const conn = await dbPool.getConnection();

    const [categories] = await conn.query(
      `SELECT 
        COALESCE(category_id, 'unknown') as category,
        COUNT(*) as count
      FROM books
      WHERE user_id = ?
      GROUP BY category_id
      ORDER BY count DESC`,
      [req.user.id]
    );

    conn.release();

    res.json(categories);

  } catch (err) {
    console.error("❌ Erreur GET by-category:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

// GET - Livres les plus empruntés
router.get("/top-books", verifyToken, async (req, res) => {
  try {
    const conn = await dbPool.getConnection();

    const [topBooks] = await conn.query(
      `SELECT 
        b.id,
        b.title,
        b.author,
        COUNT(l.id) as loanCount
      FROM books b
      LEFT JOIN loans l ON b.id = l.book_id
      WHERE b.user_id = ?
      GROUP BY b.id
      ORDER BY loanCount DESC
      LIMIT 5`,
      [req.user.id]
    );

    conn.release();

    res.json(topBooks);

  } catch (err) {
    console.error("❌ Erreur GET top-books:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

module.exports = router;
