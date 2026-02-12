// Modèle Book - Représente un livre dans la bibliothèque
// Propriétés: id, userId, title, author, statut, ISBN, description, couverture

class BookModel {
  final int id;
  final int userId;
  final int? categoryId;
  final String title;
  final String author;
  final String? isbn;
  final String? description;
  final String? coverImage;
  final String? pdfPath;
  final String status; // available, borrowed, reserved
  final DateTime? createdAt;

  BookModel({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.title,
    required this.author,
    this.isbn,
    this.description,
    this.coverImage,
    this.pdfPath,
    required this.status,
    this.createdAt,
  });

  /// Parse JSON depuis le backend
  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      categoryId: json['category_id'],
      title: json['title'] ?? "Sans titre",
      author: json['author'] ?? "Auteur inconnu",
      isbn: json['isbn'],
      description: json['description'],
      coverImage: json['cover_image'],
      pdfPath: json['pdf_path'],
      status: json['status'] ?? "available",
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  /// Convertir en JSON pour envoyer au backend
  Map<String, dynamic> toJson() {
    return {
      "user_id": userId,
      "category_id": categoryId,
      "title": title,
      "author": author,
      "isbn": isbn,
      "description": description,
      "cover_image": coverImage,
      "pdf_path": pdfPath,
      "status": status,
    };
  }

  /// Vérifier si le livre est disponible
  bool get isAvailable => status == "available";

  /// Vérifier si le livre est emprunté
  bool get isBorrowed => status == "borrowed";

  /// Créer une copie modifiée
  BookModel copyWith({
    int? id,
    int? userId,
    int? categoryId,
    String? title,
    String? author,
    String? isbn,
    String? description,
    String? coverImage,
    String? pdfPath,
    String? status,
    DateTime? createdAt,
  }) {
    return BookModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      author: author ?? this.author,
      isbn: isbn ?? this.isbn,
      description: description ?? this.description,
      coverImage: coverImage ?? this.coverImage,
      pdfPath: pdfPath ?? this.pdfPath,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
