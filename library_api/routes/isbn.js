// Routes pour les services ISBN
// Permet de récupérer les informations d'un livre via son ISBN

const express = require("express");
const router = express.Router();
const verifyToken = require("../middleware/auth");
const https = require("https");

// GET - Rechercher un livre par ISBN via OpenLibrary
router.get("/search/:isbn", verifyToken, async (req, res) => {
  try {
    const isbn = req.params.isbn.replace(/[^0-9X]/g, "");

    if (isbn.length < 10 || isbn.length > 13) {
      return res.status(400).json({ error: "ISBN invalide" });
    }

    // Appeler OpenLibrary API
    https.get(`https://openlibrary.org/isbn/${isbn}.json`, (apiRes) => {
      let data = "";

      apiRes.on("data", (chunk) => {
        data += chunk;
      });

      apiRes.on("end", () => {
        if (apiRes.statusCode === 200) {
          try {
            const book = JSON.parse(data);
            res.json({
              title: book.title || "Titre inconnu",
              author: book.authors?.[0]?.name || "Auteur inconnu",
              isbn: isbn,
              description: book.description?.value || book.description || null,
              coverImage: book.cover_id ? `https://covers.openlibrary.org/b/id/${book.cover_id}-M.jpg` : null,
              published: book.first_publish_date || null,
            });
          } catch (err) {
            res.status(500).json({ error: "Erreur parsing données" });
          }
        } else {
          res.status(404).json({ error: "Livre non trouvé" });
        }
      });
    }).on("error", (err) => {
      console.error("❌ Erreur API ISBN:", err.message);
      res.status(500).json({ error: "Erreur serveur" });
    });

  } catch (err) {
    console.error("❌ Erreur GET isbn/search:", err.message);
    res.status(500).json({ error: "Erreur serveur" });
  }
});

module.exports = router;
