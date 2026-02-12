// Page de liste des livres avec CRUD
// Affiche les livres de l'utilisateur, permet ajouter/modifier/supprimer

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/book_provider.dart';
import '../models/book_model.dart';
import '../providers/auth_provider.dart';
import 'add_edit_book_page.dart';
import 'book_details_page.dart';

class BooksListPage extends StatefulWidget {
  const BooksListPage({super.key});

  @override
  State<BooksListPage> createState() => _BooksListPageState();
}

class _BooksListPageState extends State<BooksListPage> {
  String _searchQuery = "";
  String _filterStatus = "all";

  @override
  void initState() {
    super.initState();
    context.read<BookProvider>().fetchBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BookProvider>(
      builder: (context, bookProvider, _) {
        final auth = Provider.of<AuthProvider>(context);
        List<BookModel> displayBooks = bookProvider.books;

        // Filtrer par statut
        if (_filterStatus != "all") {
          displayBooks = displayBooks.where((b) => b.status == _filterStatus).toList();
        }

        // Rechercher
        if (_searchQuery.isNotEmpty) {
          displayBooks = displayBooks
              .where((b) =>
                  b.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  b.author.toLowerCase().contains(_searchQuery.toLowerCase()))
              .toList();
        }

        return Scaffold(
          body: Column(
            children: [
              // Search et Filter
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    TextField(
                      onChanged: (value) => setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        hintText: "Rechercher un livre...",
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _filterChip("Tous", "all"),
                          _filterChip("Disponibles", "available"),
                          _filterChip("Empruntés", "borrowed"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Liste des livres
              Expanded(
                child: bookProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : displayBooks.isEmpty
                        ? const Center(
                            child: Text("Aucun livre trouvé"),
                          )
                        : ListView.builder(
                            itemCount: displayBooks.length,
                            itemBuilder: (context, index) {
                              final book = displayBooks[index];
                              return _bookCard(context, book);
                            },
                          ),
              ),
            ],
          ),
          floatingActionButton: (auth.user != null && (auth.user!.role == 'librarian' || auth.user!.role == 'admin'))
              ? FloatingActionButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddEditBookPage(),
                      ),
                    ).then((_) => context.read<BookProvider>().fetchBooks());
                  },
                  child: const Icon(Icons.add),
                )
              : null,
        );
      },
    );
  }

  Widget _filterChip(String label, String value) {
    final isSelected = _filterStatus == value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _filterStatus = value);
        },
      ),
    );
  }

  Widget _bookCard(BuildContext context, BookModel book) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListTile(
        leading: book.coverImage != null
            ? Image.network(book.coverImage!, width: 50, height: 70, fit: BoxFit.cover)
            : Container(
                width: 50,
                height: 70,
                color: Colors.grey[300],
                child: const Icon(Icons.book),
              ),
        title: Text(book.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Par ${book.author}"),
            Chip(
              label: Text(book.status),
              backgroundColor: book.isAvailable ? Colors.green[100] : Colors.orange[100],
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookDetailsPage(bookId: book.id),
            ),
          );
        },
        trailing: PopupMenuButton(
          onSelected: (value) async {
            if (value == "edit") {
              final auth = Provider.of<AuthProvider>(context, listen: false);
              if (auth.user != null && (auth.user!.role == 'librarian' || auth.user!.role == 'admin')) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddEditBookPage(book: book),
                  ),
                ).then((_) => context.read<BookProvider>().fetchBooks());
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Accès refusé')));
              }
            } else if (value == "delete") {
              final auth = Provider.of<AuthProvider>(context, listen: false);
              if (auth.user == null || (auth.user!.role != 'librarian' && auth.user!.role != 'admin')) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Accès refusé')));
                return;
              }

              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Supprimer?"),
                  content: Text("Êtes-vous sûr de vouloir supprimer '${book.title}'?"),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Non")),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Oui")),
                  ],
                ),
              );
              if (confirm == true && mounted) {
                await context.read<BookProvider>().deleteBook(book.id);
              }
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: "edit", child: Text("Modifier")),
            const PopupMenuItem(value: "delete", child: Text("Supprimer")),
          ],
        ),
      ),
    );
  }
}
