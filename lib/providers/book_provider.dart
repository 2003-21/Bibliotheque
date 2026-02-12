// Provider pour les livres - Gère CRUD et état des livres
// Récupère, crée, modifie, supprime les livres

import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/book_model.dart';

class BookProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  List<BookModel> _books = [];
  BookModel? _selectedBook;
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  int _totalBooks = 0;
  int _booksPerPage = 20;

  // Getters
  List<BookModel> get books => _books;
  BookModel? get selectedBook => _selectedBook;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get currentPage => _currentPage;
  int get totalBooks => _totalBooks;
  bool get hasNextPage => (_currentPage * _booksPerPage) < _totalBooks;

  /// Récupérer les livres de l'utilisateur (paginé)
  Future<void> fetchBooks({int page = 1}) async {
    _isLoading = true;
    _errorMessage = null;
    _currentPage = page;
    notifyListeners();

    try {
      final response = await _api.get("/books?page=$page&limit=$_booksPerPage");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _books = (data['books'] as List)
            .map((b) => BookModel.fromJson(b))
            .toList();
        _totalBooks = data['total'] ?? 0;
        _errorMessage = null;
      } else {
        _errorMessage = "Erreur au chargement des livres";
      }
    } catch (e) {
      _errorMessage = "Erreur: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Récupérer un livre spécifique
  Future<void> fetchBook(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _api.get("/books/$id");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _selectedBook = BookModel.fromJson(data);
        _errorMessage = null;
      } else {
        _errorMessage = "Livre non trouvé";
      }
    } catch (e) {
      _errorMessage = "Erreur: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Créer un nouveau livre
  Future<bool> createBook(BookModel book) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _api.post("/books", book.toJson());

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        _books.insert(0, BookModel.fromJson(data));
        _totalBooks++;
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        final data = jsonDecode(response.body);
        _errorMessage = data['error'] ?? "Erreur à la création";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = "Erreur: $e";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Mettre à jour un livre
  Future<bool> updateBook(int id, BookModel book) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _api.put("/books/$id", book.toJson());

      if (response.statusCode == 200) {
        final index = _books.indexWhere((b) => b.id == id);
        if (index != -1) {
          _books[index] = book;
        }
        if (_selectedBook?.id == id) {
          _selectedBook = book;
        }
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = "Erreur lors de la mise à jour";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = "Erreur: $e";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Supprimer un livre
  Future<bool> deleteBook(int id) async {
    try {
      final response = await _api.delete("/books/$id");

      if (response.statusCode == 200) {
        _books.removeWhere((b) => b.id == id);
        if (_selectedBook?.id == id) {
          _selectedBook = null;
        }
        _totalBooks--;
        notifyListeners();
        return true;
      } else {
        _errorMessage = "Erreur lors de la suppression";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = "Erreur: $e";
      notifyListeners();
      return false;
    }
  }

  /// Filtrer les livres par statut
  List<BookModel> getBooksByStatus(String status) {
    return _books.where((b) => b.status == status).toList();
  }

  /// Rechercher des livres par titre ou auteur
  List<BookModel> searchBooks(String query) {
    final lowerQuery = query.toLowerCase();
    return _books
        .where((b) =>
            b.title.toLowerCase().contains(lowerQuery) ||
            b.author.toLowerCase().contains(lowerQuery))
        .toList();
  }

  /// Effacer les messages d'erreur
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
