// Provider pour les emprunts - Gère CRUD et état des emprunts
// Récupère, crée, retourne les emprunts

import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/loan_model.dart';

class LoanProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  List<LoanModel> _loans = [];
  LoanModel? _selectedLoan;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<LoanModel> get loans => _loans;
  List<LoanModel> get activeLoans => _loans.where((l) => l.isActive).toList();
  List<LoanModel> get returnedLoans => _loans.where((l) => !l.isActive).toList();
  List<LoanModel> get overdueLoans => _loans.where((l) => l.isOverdue).toList();
  LoanModel? get selectedLoan => _selectedLoan;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Récupérer tous les emprunts
  Future<void> fetchLoans({String filter = "all"}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _api.get("/loans?filter=$filter");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        _loans = data.map((l) => LoanModel.fromJson(l)).toList();
        _errorMessage = null;
      } else {
        _errorMessage = "Erreur au chargement des emprunts";
      }
    } catch (e) {
      _errorMessage = "Erreur: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Récupérer les emprunts actifs
  Future<void> fetchActiveLoans() async {
    await fetchLoans(filter: "active");
  }

  /// Récupérer les emprunts retournés
  Future<void> fetchReturnedLoans() async {
    await fetchLoans(filter: "returned");
  }

  /// Récupérer un emprunt spécifique
  Future<void> fetchLoan(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _api.get("/loans/$id");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _selectedLoan = LoanModel.fromJson(data);
        _errorMessage = null;
      } else {
        _errorMessage = "Emprunt non trouvé";
      }
    } catch (e) {
      _errorMessage = "Erreur: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Créer un nouvel emprunt
  Future<bool> createLoan(int bookId, {DateTime? dueDate}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _api.post("/loans", {
        "book_id": bookId,
        "borrowed_at": DateTime.now().toIso8601String(),
        if (dueDate != null) "due_date": dueDate.toIso8601String(),
      });

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        _loans.insert(0, LoanModel.fromJson(data));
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

  /// Retourner un emprunt
  Future<bool> returnLoan(int loanId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _api.put("/loans/$loanId/return", {});

      if (response.statusCode == 200) {
        final index = _loans.indexWhere((l) => l.id == loanId);
        if (index != -1) {
          _loans[index] = _loans[index].copyWith(
            returnedAt: DateTime.now(),
          );
        }
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = "Erreur lors du retour";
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

  /// Supprimer un emprunt
  Future<bool> deleteLoan(int loanId) async {
    try {
      final response = await _api.delete("/loans/$loanId");

      if (response.statusCode == 200) {
        _loans.removeWhere((l) => l.id == loanId);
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

  /// Créer une copie du LoanModel avec les champs modifiés
  LoanModel _copyWithLoan(LoanModel loan, {DateTime? returnedAt}) {
    return LoanModel(
      id: loan.id,
      userId: loan.userId,
      bookId: loan.bookId,
      borrowedAt: loan.borrowedAt,
      dueDate: loan.dueDate,
      returnedAt: returnedAt ?? loan.returnedAt,
    );
  }

  /// Effacer les messages d'erreur
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}