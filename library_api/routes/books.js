// Routes CRUD pour les livres
// Gère: lister, créer, récupérer, modifier, supprimer des livres

const express = require("express");
const router = express.Router();
const dbPool = require("../config/db");
const verifyToken = require("../middleware/auth");
const multer = require('multer');
const path = require('path');
const fs = require('fs');

// Préparer dossier uploads
const uploadDir = path.join(__dirname, '..', 'uploads');
if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir);

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, uploadDir),
  filename: (req, file, cb) => cb(null, Date.now() + '_' + file.originalname.replace(/\s+/g,'_')),
});

const upload = multer({
  storage,
  fileFilter: (req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase();
    if (ext === '.pdf') cb(null, true);
    else cb(new Error('Only PDFs are allowed'), false);
  }
});

// GET - Tous les livres (paginés)
// Tous peuvent lister; bibliothécaire/admin peut voir et gérer
router.get("/", verifyToken, async (req, res) => {
  try {
    const { page = 1, limit = 10 } = req.query;
    const offset = (page - 1) * limit;

    const conn = await dbPool.getConnection();

    const [books] = await conn.query(
      "SELECT * FROM books ORDER BY created_at DESC LIMIT ? OFFSET ?",
      [parseInt(limit), offset]
    );

    const [count] = await conn.query(
      "SELECT COUNT(*) as total FROM books",
      []
    );

    conn.release();

    res.json({
      books,
      total: count[0].total,
      page: parseInt(page),
      limit: parseInt(limit),
    });

  } catch (err) {
    console.error("❌ Erreur GET books:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

// GET - Un livre spécifique
router.get("/:id", verifyToken, async (req, res) => {
  try {
    const conn = await dbPool.getConnection();

    const [books] = await conn.query(
      "SELECT * FROM books WHERE id = ?",
      [req.params.id]
    );

    conn.release();

    if (books.length === 0) {
      return res.status(404).json({ error: "Livre non trouvé" });
    }

    res.json(books[0]);

  } catch (err) {
    console.error("❌ Erreur GET book:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

// POST - Créer un livre (seulement bibliothécaire / admin)
router.post("/", verifyToken, async (req, res) => {
  try {
    // Vérifier rôle
    if (!req.user.role || (req.user.role !== 'librarian' && req.user.role !== 'admin')) {
      return res.status(403).json({ error: 'Accès refusé: droits insuffisants' });
    }

    const { title, author, isbn, description, coverImage, pdf_path, status, categoryId } = req.body;

    if (!title || !author) {
      return res.status(400).json({ error: "Titre et auteur obligatoires" });
    }

    const conn = await dbPool.getConnection();

    const [result] = await conn.query(
      "INSERT INTO books (user_id, title, author, isbn, description, cover_image, pdf_path, status, category_id) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
      [req.user.id, title, author, isbn || null, description || null, coverImage || null, pdf_path || null, status || "available", categoryId || null]
    );

    conn.release();

    console.log(`✅ Livre créé: ${title}`);
    res.status(201).json({
      id: result.insertId,
      user_id: req.user.id,
      title,
      author,
      isbn,
      description,
      cover_image: coverImage,
      pdf_path: pdf_path || null,
      status: status || "available",
      category_id: categoryId,
    });

  } catch (err) {
    console.error("❌ Erreur POST book:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

// POST - Upload PDF (bibliothécaire / admin)
router.post('/upload', verifyToken, upload.single('pdf'), (req, res) => {
  try {
    if (!req.user.role || (req.user.role !== 'librarian' && req.user.role !== 'admin')) {
      return res.status(403).json({ error: 'Accès refusé: droits insuffisants' });
    }
    if (!req.file) return res.status(400).json({ error: 'Fichier manquant' });
    const publicPath = `/uploads/${req.file.filename}`;
    res.json({ pdf_path: publicPath });
  } catch (err) {
    console.error('❌ Upload error', err.message);
    res.status(500).json({ error: 'Erreur upload' });
  }
});

// PUT - Modifier un livre (bibliothécaire / admin)
router.put("/:id", verifyToken, async (req, res) => {
  try {
    const { title, author, isbn, description, coverImage, pdf_path, status, categoryId } = req.body;

    // Only librarian or admin can edit
    if (!req.user.role || (req.user.role !== 'librarian' && req.user.role !== 'admin')) {
      return res.status(403).json({ error: 'Accès refusé: droits insuffisants' });
    }

    const conn = await dbPool.getConnection();

    // Vérifier que le livre existe
    const [books] = await conn.query(
      "SELECT id FROM books WHERE id = ?",
      [req.params.id]
    );

    if (books.length === 0) {
      conn.release();
      return res.status(404).json({ error: "Livre non trouvé" });
    }

    // Mettre à jour
    await conn.query(
      "UPDATE books SET title = ?, author = ?, isbn = ?, description = ?, cover_image = ?, pdf_path = ?, status = ?, category_id = ? WHERE id = ?",
      [title, author, isbn || null, description || null, coverImage || null, pdf_path || null, status, categoryId || null, req.params.id]
    );

    conn.release();

    console.log(`✅ Livre modifié: ${req.params.id}`);
    res.json({ message: "Livre modifié" });

  } catch (err) {
    console.error("❌ Erreur PUT book:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

// DELETE - Supprimer un livre
router.delete("/:id", verifyToken, async (req, res) => {
  try {
    const conn = await dbPool.getConnection();

    // Vérifier que le livre appartient à l'utilisateur
    const [books] = await conn.query(
      "SELECT id FROM books WHERE id = ? AND user_id = ?",
      [req.params.id, req.user.id]
    );

    if (books.length === 0) {
      conn.release();
      return res.status(404).json({ error: "Livre non trouvé" });
    }

    await conn.query("DELETE FROM books WHERE id = ?", [req.params.id]);

    conn.release();

    console.log(`✅ Livre supprimé: ${req.params.id}`);
    res.json({ message: "Livre supprimé" });

  } catch (err) {
    console.error("❌ Erreur DELETE book:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

module.exports = router;
