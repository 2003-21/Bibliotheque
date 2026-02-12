// Modèle User - Représente un utilisateur de l'application
// Propriétés: id, username, email, token (optionnel)

class UserModel {
  final int id;
  final String username;
  final String email;
  final String? token;
  final String role;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.token,
    this.role = 'user',
  });

  /// Parse JSON depuis le backend
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      username: json['username'] ?? "",
      email: json['email'] ?? "",
      token: json['token'],
      role: json['role'] ?? 'user',
    );
  }

  /// Convertir en JSON
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "username": username,
      "email": email,
      if (token != null) "token": token,
      "role": role,
    };
  }

  /// Créer une copie modifiée
  UserModel copyWith({
    int? id,
    String? username,
    String? email,
    String? token,
    String? role,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      token: token ?? this.token,
      role: role ?? this.role,
    );
  }
}
