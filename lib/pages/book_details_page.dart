// Page de détails d'un livre
// Affiche les informations complètes et permet d'emprunter

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/book_provider.dart';
import '../providers/loan_provider.dart';

class BookDetailsPage extends StatefulWidget {
  final int bookId;
  const BookDetailsPage({required this.bookId, super.key});

  @override
  State<BookDetailsPage> createState() => _BookDetailsPageState();
}

class _BookDetailsPageState extends State<BookDetailsPage> {
  @override
  void initState() {
    super.initState();
    context.read<BookProvider>().fetchBook(widget.bookId);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BookProvider>(
      builder: (context, bookProvider, _) {
        final book = bookProvider.selectedBook;

        if (bookProvider.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (book == null) {
          return Scaffold(
            appBar: AppBar(title: const Text("Livre non trouvé")),
            body: const Center(child: Text("Le livre n'a pas pu être chargé")),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text("Détails du livre")),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image de couverture
                if (book.coverImage != null)
                  SizedBox(
                    width: double.infinity,
                    height: 300,
                    child: Image.network(
                      book.coverImage!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.book, size: 100),
                          ),
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    height: 300,
                    color: Colors.grey[300],
                    child: const Icon(Icons.book, size: 100),
                  ),

                // Informations
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "de ${book.author}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Statut
                      Chip(
                        label: Text(book.status),
                        backgroundColor:
                            book.isAvailable ? Colors.green[100] : Colors.orange[100],
                      ),
                      const SizedBox(height: 16),

                      // ISBN
                      if (book.isbn != null) ...[
                        const Text(
                          "ISBN",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(book.isbn!),
                        const SizedBox(height: 16),
                      ],

                      // Description
                      if (book.description != null) ...[
                        const Text(
                          "Description",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(book.description!),
                        const SizedBox(height: 16),
                      ],

                      // Bouton d'emprunt
                      if (book.isAvailable)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              final success =
                                  await context.read<LoanProvider>().createLoan(book.id);
                              if (success && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Livre emprunté!")),
                                );
                                Navigator.pop(context);
                              }
                            },
                            child: const Text("Emprunter ce livre"),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
