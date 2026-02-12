const express = require('express');
const router = express.Router();
const dbPool = require('../config/db');
const verifyToken = require('../middleware/auth');

// GET - Lister tous les utilisateurs (admin only)
router.get('/users', verifyToken, async (req, res) => {
  try {
    if (!req.user.role || req.user.role !== 'admin') return res.status(403).json({ error: 'Accès refusé' });
    const conn = await dbPool.getConnection();
    const [users] = await conn.query('SELECT id, username, email, role, created_at FROM users ORDER BY id');
    conn.release();
    res.json({ users });
  } catch (err) {
    console.error('❌ Admin users list error', err.message);
    res.status(500).json({ error: 'Erreur serveur' });
  }
});

// PUT - Modifier le rôle d'un utilisateur (admin only)
router.put('/users/:id/role', verifyToken, async (req, res) => {
  try {
    if (!req.user.role || req.user.role !== 'admin') return res.status(403).json({ error: 'Accès refusé' });
    const { role } = req.body;
    if (!role) return res.status(400).json({ error: 'Role requis' });
    const conn = await dbPool.getConnection();
    await conn.query('UPDATE users SET role = ? WHERE id = ?', [role, req.params.id]);
    conn.release();
    res.json({ message: 'Role mis à jour' });
  } catch (err) {
    console.error('❌ Admin update role error', err.message);
    res.status(500).json({ error: 'Erreur serveur' });
  }
});

// DELETE - Supprimer un utilisateur (admin only)
router.delete('/users/:id', verifyToken, async (req, res) => {
  try {
    if (!req.user.role || req.user.role !== 'admin') return res.status(403).json({ error: 'Accès refusé' });
    const conn = await dbPool.getConnection();
    await conn.query('DELETE FROM users WHERE id = ?', [req.params.id]);
    conn.release();
    res.json({ message: 'Utilisateur supprimé' });
  } catch (err) {
    console.error('❌ Admin delete user error', err.message);
    res.status(500).json({ error: 'Erreur serveur' });
  }
});

module.exports = router;
