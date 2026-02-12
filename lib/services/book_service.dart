import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import '../models/book_model.dart';

class BookService {
  final ApiService _api = ApiService();

  Future<List<BookModel>> getBooks() async {
    final response = await _api.get("/books");
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => BookModel.fromJson(json)).toList();
    }
    return [];
  }

  Future<bool> addBook(BookModel book) async {
    final response = await _api.post("/books", book.toJson());
    return response.statusCode == 201;
  }

  Future<bool> updateBook(int id, BookModel book) async {
    final response = await _api.post("/books/$id", book.toJson()); // PUT si backend supporte
    return response.statusCode == 200;
  }

  Future<bool> deleteBook(int id) async {
    final response = await _api.post("/books/$id/delete", {}); // DELETE si backend supporte
    return response.statusCode == 200;
  }
}
