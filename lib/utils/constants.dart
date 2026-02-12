// Constantes et utilitaires globaux de l'application

const String appName = "Bibliothèque en Ligne";
const String appVersion = "1.0.0";

// URLs API (à adapter à votre environnement)
const String apiBaseUrl = "http://localhost:3000/api";

// Constantes de validation
const int minPasswordLength = 6;
const int minUsernameLength = 3;

// Statuts des livres
const String bookStatusAvailable = "available";
const String bookStatusBorrowed = "borrowed";
const String bookStatusReserved = "reserved";

// Mappings pour les labels
const Map<String, String> bookStatusLabels = {
  bookStatusAvailable: "Disponible",
  bookStatusBorrowed: "Emprunté",
  bookStatusReserved: "Réservé",
};

// Erreurs courantes
const String errorNoInternet = "Pas de connexion internet";
const String errorServerError = "Erreur serveur";
const String errorUnauthorized = "Non autorisé";
const String errorInvalidInput = "Données invalides";

/// Formater une date en format lisible
String formatDate(DateTime? date) {
  if (date == null) return "N/A";
  return "${date.day}/${date.month}/${date.year}";
}

/// Vérifier si un email est valide
bool isValidEmail(String email) {
  return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
      .hasMatch(email);
}

/// Vérifier si un mot de passe est valide
bool isValidPassword(String password) {
  return password.length >= minPasswordLength;
}
