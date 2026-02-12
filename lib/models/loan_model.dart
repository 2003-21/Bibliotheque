// Modèle Loan - Représente un emprunt de livre
// Propriétés: id, userId, bookId, dates, statut

class LoanModel {
  final int id;
  final int userId;
  final int bookId;
  final DateTime borrowedAt;
  final DateTime? dueDate;
  final DateTime? returnedAt;

  LoanModel({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.borrowedAt,
    this.dueDate,
    this.returnedAt,
  });

  /// Parse JSON depuis le backend
  factory LoanModel.fromJson(Map<String, dynamic> json) {
    return LoanModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      bookId: json['book_id'] ?? 0,
      borrowedAt: DateTime.parse(json['borrowed_at'] ?? DateTime.now().toString()),
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      returnedAt: json['returned_at'] != null ? DateTime.parse(json['returned_at']) : null,
    );
  }

  /// Convertir en JSON pour envoyer au backend
  Map<String, dynamic> toJson() {
    return {
      "user_id": userId,
      "book_id": bookId,
      "borrowed_at": borrowedAt.toIso8601String(),
      "due_date": dueDate?.toIso8601String(),
      "returned_at": returnedAt?.toIso8601String(),
    };
  }

  /// Vérifient si l'emprunt est actif
  bool get isActive => returnedAt == null;

  /// Vérifier si l'emprunt est en retard
  bool get isOverdue {
    if (returnedAt != null) return false;
    if (dueDate == null) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  /// Créer une copie modifiée
  LoanModel copyWith({
    int? id,
    int? userId,
    int? bookId,
    DateTime? borrowedAt,
    DateTime? dueDate,
    DateTime? returnedAt,
  }) {
    return LoanModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      bookId: bookId ?? this.bookId,
      borrowedAt: borrowedAt ?? this.borrowedAt,
      dueDate: dueDate ?? this.dueDate,
      returnedAt: returnedAt ?? this.returnedAt,
    );
  }
}
