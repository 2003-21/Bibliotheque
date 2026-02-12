import 'dart:convert';
import 'package:http/http.dart' as http;

class ISBNService {
  // Open Library API
  Future<Map<String, dynamic>?> fetchBookInfo(String isbn) async {
    final url = "https://openlibrary.org/api/books?bibkeys=ISBN:$isbn&format=json&jscmd=data";
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data.isNotEmpty) {
        final bookData = data["ISBN:$isbn"];
        if (bookData != null) {
          return {
            "title": bookData["title"] ?? "",
            "author": bookData["authors"] != null
                ? (bookData["authors"] as List).map((a) => a["name"]).join(", ")
                : "",
            "cover": bookData["cover"]?["medium"],
          };
        }
      }
    }
    return null;
  }
}
