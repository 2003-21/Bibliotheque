// Provider d'authentification - Gère login, register, logout
// Utilise Provider pattern pour la gestion d'état central

import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserModel? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// S'inscrire
  Future<bool> register(String username, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _api.postPublic("/auth/register", {
        "username": username,
        "email": email,
        "password": password,
      });

      if (response.statusCode == 201) {
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        final data = jsonDecode(response.body);
        _errorMessage = data['error'] ?? "Erreur d'inscription";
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

  /// Se connecter
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _api.postPublic("/auth/login", {
        "email": email,
        "password": password,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Sauvegarder le token
        await _api.saveToken(data['token']);
        
        // Créer l'utilisateur (inclut rôle)
        _user = UserModel.fromJson(data['user']).copyWith(token: data['token']);
        
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        final data = jsonDecode(response.body);
        _errorMessage = data['error'] ?? "Erreur de connexion";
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

  /// Se déconnecter
  Future<void> logout() async {
    try {
      await _api.postPublic("/auth/logout", {});
    } catch (e) {
      // Ignorer les erreurs
    } finally {
      await _api.deleteToken();
      _user = null;
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// Restaurer la session si un token existe
  Future<void> restoreSession() async {
    try {
      final token = await _api.getToken();
      if (token != null) {
        // Valider le token en faisant un appel API
        final response = await _api.get("/books?limit=1");
        if (response.statusCode == 200) {
          // Token valide, on reste connecté
          // _user serait restauré depuis le stockage si c'était une vraie app
        } else {
          await _api.deleteToken();
          _user = null;
        }
      }
    } catch (e) {
      await _api.deleteToken();
      _user = null;
    }
    notifyListeners();
  }

  /// Effacer les messages d'erreur
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
