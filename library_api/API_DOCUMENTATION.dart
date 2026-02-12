// Documentation des routes API du backend

/*
============================================
AUTHENTIFICATION - Routes publiques
============================================

POST /api/auth/register
  Body: {
    "username": "string",
    "email": "string",
    "password": "string"
  }
  Response: { "message": "Utilisateur créé avec succès" }
  Status: 201

POST /api/auth/login
  Body: {
    "email": "string",
    "password": "string"
  }
  Response: {
    "token": "JWT_TOKEN",
    "user": { "id": int, "username": "string", "email": "string" }
  }
  Status: 200

POST /api/auth/logout
  Auth: Required (JWT)
  Response: { "message": "Déconnecté" }
  Status: 200

============================================
LIVRES - Routes protégées
============================================

GET /api/books?page=1&limit=20
  Auth: Required
  Query: page (int), limit (int)
  Response: {
    "books": [...],
    "total": int,
    "page": int,
    "limit": int
  }
  Status: 200

GET /api/books/:id
  Auth: Required
  Response: { id, user_id, title, author, isbn, ... }
  Status: 200

POST /api/books
  Auth: Required
  Body: {
    "title": "string",
    "author": "string",
    "isbn": "string?",
    "description": "string?",
    "cover_image": "url?",
    "status": "available|borrowed|reserved",
    "category_id": "int?"
  }
  Response: Book object
  Status: 201

PUT /api/books/:id
  Auth: Required
  Body: {...same as POST...}
  Response: { "message": "Livre modifié" }
  Status: 200

DELETE /api/books/:id
  Auth: Required
  Response: { "message": "Livre supprimé" }
  Status: 200

============================================
EMPRUNTS - Routes protégées
============================================

GET /api/loans?filter=active|returned|all
  Auth: Required
  Response: [...LoanModels]
  Status: 200

GET /api/loans/:id
  Auth: Required
  Response: LoanModel
  Status: 200

POST /api/loans
  Auth: Required
  Body: {
    "book_id": int,
    "borrowed_at": "ISO datetime?",
    "due_date": "ISO datetime?"
  }
  Response: LoanModel
  Status: 201

PUT /api/loans/:id/return
  Auth: Required
  Body: {}
  Response: { "message": "Livre retourné" }
  Status: 200

DELETE /api/loans/:id
  Auth: Required
  Response: { "message": "Emprunt supprimé" }
  Status: 200

============================================
STATISTIQUES - Routes protégées
============================================

GET /api/statistics
  Auth: Required
  Response: {
    "totalBooks": int,
    "activeLoans": int,
    "returnedLoans": int,
    "booksByStatus": [...],
    "monthlyLoans": [...]
  }
  Status: 200

GET /api/statistics/by-category
  Auth: Required
  Response: [{ "category": "string", "count": int }, ...]
  Status: 200

GET /api/statistics/top-books
  Auth: Required
  Response: [{ "id": int, "title": "string", "loanCount": int }, ...]
  Status: 200

============================================
ISBN - Routes protégées
============================================

GET /api/isbn/search/:isbn
  Auth: Required
  Response: {
    "title": "string",
    "author": "string",
    "isbn": "string",
    "description": "string?",
    "coverImage": "url?",
    "published": "date?"
  }
  Status: 200 ou 404

============================================
CODES D'ERREUR
============================================

400 - Bad Request: Données invalides
401 - Unauthorized: Token manquant ou invalide
403 - Forbidden: Token expiré
404 - Not Found: Ressource non trouvée
409 - Conflict: Ressource déjà existante
500 - Internal Server Error: Erreur serveur

Format erreur:
{
  "error": "Message d'erreur descriptif"
}

============================================
AUTHENTIFICATION JWT
============================================

- Token format: Bearer <JWT_TOKEN>
- Addition à l'en-tête: Authorization: Bearer <TOKEN>
- Durée: 7 jours
- Secret: JWT_SECRET (dans .env)

Contenu du JWT:
{
  "id": int,
  "email": "string",
  "username": "string",
  "iat": timestamp,
  "exp": timestamp
}
*/
