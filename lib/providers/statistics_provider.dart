// Provider pour les statistiques - Gère les données d'analyse
// Fournit: nombre de livres, emprunts actifs, etc.

import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class StatisticsProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  Map<String, dynamic> _stats = {};
  List<dynamic> _categoryStats = [];
  List<dynamic> _topBooks = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  int get totalBooks => _stats['totalBooks'] ?? 0;
  int get activeLoans => _stats['activeLoans'] ?? 0;
  int get returnedLoans => _stats['returnedLoans'] ?? 0;
  List<dynamic> get booksByStatus => _stats['booksByStatus'] ?? [];
  List<dynamic> get monthlyLoans => _stats['monthlyLoans'] ?? [];
  List<dynamic> get categoryStats => _categoryStats;
  List<dynamic> get topBooks => _topBooks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Récupérer les statistiques globales
  Future<void> fetchStatistics() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _api.get("/statistics");

      if (response.statusCode == 200) {
        _stats = jsonDecode(response.body);
        _errorMessage = null;
      } else {
        _errorMessage = "Erreur au chargement des statistiques";
      }
    } catch (e) {
      _errorMessage = "Erreur: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Récupérer les statistiques par catégorie
  Future<void> fetchCategoryStats() async {
    try {
      final response = await _api.get("/statistics/by-category");

      if (response.statusCode == 200) {
        _categoryStats = jsonDecode(response.body);
      } else {
        _errorMessage = "Erreur au chargement des catégories";
      }
    } catch (e) {
      _errorMessage = "Erreur: $e";
    }

    notifyListeners();
  }

  /// Récupérer les livres les plus empruntés
  Future<void> fetchTopBooks() async {
    try {
      final response = await _api.get("/statistics/top-books");

      if (response.statusCode == 200) {
        _topBooks = jsonDecode(response.body);
      } else {
        _errorMessage = "Erreur au chargement des top livres";
      }
    } catch (e) {
      _errorMessage = "Erreur: $e";
    }

    notifyListeners();
  }

  /// Charger toutes les statistiques
  Future<void> loadAllStatistics() async {
    await Future.wait([
      fetchStatistics(),
      fetchCategoryStats(),
      fetchTopBooks(),
    ]);
  }

  /// Effacer les messages d'erreur
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
