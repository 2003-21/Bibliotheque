// Routes CRUD pour les emprunts
// Gère: lister, créer, retourner les emprunts

const express = require("express");
const router = express.Router();
const dbPool = require("../config/db");
const verifyToken = require("../middleware/auth");

// GET - Tous les emprunts de l'utilisateur
router.get("/", verifyToken, async (req, res) => {
  try {
    const { filter = "active" } = req.query; // active, returned, all

    const conn = await dbPool.getConnection();

    let query = "SELECT * FROM loans WHERE user_id = ?";
    const params = [req.user.id];

    if (filter === "active") {
      query += " AND returned_at IS NULL";
    } else if (filter === "returned") {
      query += " AND returned_at IS NOT NULL";
    }

    query += " ORDER BY borrowed_at DESC";

    const [loans] = await conn.query(query, params);

    conn.release();

    res.json(loans);

  } catch (err) {
    console.error("❌ Erreur GET loans:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

// GET - Détails d'un emprunt
router.get("/:id", verifyToken, async (req, res) => {
  try {
    const conn = await dbPool.getConnection();

    const [loans] = await conn.query(
      "SELECT * FROM loans WHERE id = ? AND user_id = ?",
      [req.params.id, req.user.id]
    );

    conn.release();

    if (loans.length === 0) {
      return res.status(404).json({ error: "Emprunt non trouvé" });
    }

    res.json(loans[0]);

  } catch (err) {
    console.error("❌ Erreur GET loan:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

// POST - Créer un emprunt (emprunter un livre)
router.post("/", verifyToken, async (req, res) => {
  try {
    const { bookId, borrowedAt, dueDate } = req.body;

    if (!bookId) {
      return res.status(400).json({ error: "ID du livre requis" });
    }

    const conn = await dbPool.getConnection();

    // Vérifier que le livre appartient à l'utilisateur
    const [books] = await conn.query(
      "SELECT id, status FROM books WHERE id = ? AND user_id = ?",
      [bookId, req.user.id]
    );

    if (books.length === 0) {
      conn.release();
      return res.status(404).json({ error: "Livre non trouvé" });
    }

    // Créer l'emprunt
    const [result] = await conn.query(
      "INSERT INTO loans (user_id, book_id, borrowed_at, due_date) VALUES (?, ?, ?, ?)",
      [req.user.id, bookId, borrowedAt || new Date(), dueDate || null]
    );

    // Mettre à jour le statut du livre
    await conn.query(
      "UPDATE books SET status = 'borrowed' WHERE id = ?",
      [bookId]
    );

    conn.release();

    console.log(`✅ Emprunt créé pour le livre: ${bookId}`);
    res.status(201).json({
      id: result.insertId,
      user_id: req.user.id,
      book_id: bookId,
      borrowed_at: borrowedAt || new Date(),
      due_date: dueDate,
      returned_at: null,
    });

  } catch (err) {
    console.error("❌ Erreur POST loan:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

// PUT - Retourner un emprunt (marquer comme retourné)
router.put("/:id/return", verifyToken, async (req, res) => {
  try {
    const conn = await dbPool.getConnection();

    // Vérifier que l'emprunt appartient à l'utilisateur
    const [loans] = await conn.query(
      "SELECT id, book_id FROM loans WHERE id = ? AND user_id = ?",
      [req.params.id, req.user.id]
    );

    if (loans.length === 0) {
      conn.release();
      return res.status(404).json({ error: "Emprunt non trouvé" });
    }

    const loan = loans[0];

    // Marquer l'emprunt comme retourné
    await conn.query(
      "UPDATE loans SET returned_at = ? WHERE id = ?",
      [new Date(), req.params.id]
    );

    // Mettre à jour le statut du livre
    await conn.query(
      "UPDATE books SET status = 'available' WHERE id = ?",
      [loan.book_id]
    );

    conn.release();

    console.log(`✅ Livre retourné: ${loan.book_id}`);
    res.json({ message: "Livre retourné" });

  } catch (err) {
    console.error("❌ Erreur PUT loan/return:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

// DELETE - Supprimer un emprunt
router.delete("/:id", verifyToken, async (req, res) => {
  try {
    const conn = await dbPool.getConnection();

    // Vérifier que l'emprunt appartient à l'utilisateur
    const [loans] = await conn.query(
      "SELECT id, book_id FROM loans WHERE id = ? AND user_id = ?",
      [req.params.id, req.user.id]
    );

    if (loans.length === 0) {
      conn.release();
      return res.status(404).json({ error: "Emprunt non trouvé" });
    }

    const loan = loans[0];

    // Si pas encore retourné, remettre le livre comme disponible
    const [loanData] = await conn.query(
      "SELECT returned_at FROM loans WHERE id = ?",
      [req.params.id]
    );

    if (!loanData[0].returned_at) {
      await conn.query(
        "UPDATE books SET status = 'available' WHERE id = ?",
        [loan.book_id]
      );
    }

    await conn.query("DELETE FROM loans WHERE id = ?", [req.params.id]);

    conn.release();

    console.log(`✅ Emprunt supprimé: ${req.params.id}`);
    res.json({ message: "Emprunt supprimé" });

  } catch (err) {
    console.error("❌ Erreur DELETE loan:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

module.exports = router;
