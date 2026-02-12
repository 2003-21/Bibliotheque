// Service API - Gère toutes les communications HTTP avec le backend
// Utilisé par les providers pour faire les appels API

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  // URL de l'API Backend
  // LOCAL: http://localhost:3000/api
  // PRODUCTION (Railway): https://biblioapp-api.railway.app/api
  
  static const String baseUrl = "http://localhost:3000/api";
  // À décommenter pour production:
  // static const String baseUrl = "https://votre-app.railway.app/api";
  
  final storage = const FlutterSecureStorage();
  final client = http.Client();

  /// Récupérer le token JWT stocké
  Future<String?> getToken() async {
    return await storage.read(key: "auth_token");
  }

  /// Sauvegarder le token JWT
  Future<void> saveToken(String token) async {
    await storage.write(key: "auth_token", value: token);
  }

  /// Supprimer le token JWT
  Future<void> deleteToken() async {
    await storage.delete(key: "auth_token");
  }

  /// Faire une requête GET protégée
  Future<http.Response> get(String endpoint) async {
    try {
      final token = await getToken();
      final response = await client.get(
        Uri.parse("$baseUrl$endpoint"),
        headers: {
          "Content-Type": "application/json",
          if (token != null) "Authorization": "Bearer $token"
        },
      ).timeout(const Duration(seconds: 10));

      return response;
    } catch (e) {
      throw Exception("Erreur GET: $e");
    }
  }

  /// Faire une requête POST protégée
  Future<http.Response> post(String endpoint, Map<String, dynamic> data) async {
    try {
      final token = await getToken();
      final response = await client.post(
        Uri.parse("$baseUrl$endpoint"),
        headers: {
          "Content-Type": "application/json",
          if (token != null) "Authorization": "Bearer $token"
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 10));

      return response;
    } catch (e) {
      throw Exception("Erreur POST: $e");
    }
  }

  /// Faire une requête PUT protégée
  Future<http.Response> put(String endpoint, Map<String, dynamic> data) async {
    try {
      final token = await getToken();
      final response = await client.put(
        Uri.parse("$baseUrl$endpoint"),
        headers: {
          "Content-Type": "application/json",
          if (token != null) "Authorization": "Bearer $token"
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 10));

      return response;
    } catch (e) {
      throw Exception("Erreur PUT: $e");
    }
  }

  /// Faire une requête DELETE protégée
  Future<http.Response> delete(String endpoint) async {
    try {
      final token = await getToken();
      final response = await client.delete(
        Uri.parse("$baseUrl$endpoint"),
        headers: {
          "Content-Type": "application/json",
          if (token != null) "Authorization": "Bearer $token"
        },
      ).timeout(const Duration(seconds: 10));

      return response;
    } catch (e) {
      throw Exception("Erreur DELETE: $e");
    }
  }

  /// Faire une requête POST non-protégée (login/register)
  Future<http.Response> postPublic(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await client.post(
        Uri.parse("$baseUrl$endpoint"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 10));

      return response;
    } catch (e) {
      throw Exception("Erreur POST Public: $e");
    }
  }
}
