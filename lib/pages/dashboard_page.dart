import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/book_provider.dart';
import '../models/book_model.dart';
import 'add_edit_book_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<BookProvider>().loadBooks();
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = context.watch<BookProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bibliothèque"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => bookProvider.loadBooks(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: bookProvider.books.isEmpty
            ? const Center(child: Text("Aucun livre trouvé"))
            : ListView.builder(
                itemCount: bookProvider.books.length,
                itemBuilder: (context, index) {
                  final book = bookProvider.books[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: book.coverImage != null
                          ? Image.network(book.coverImage!)
                          : const Icon(Icons.book, size: 40),
                      title: Text(book.title),
                      subtitle: Text("${book.author}\nStatus: ${book.status}"),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AddEditBookPage(book: book),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text("Supprimer le livre ?"),
                                  content: Text(book.title),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text("Annuler"),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text("Supprimer"),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm ?? false) {
                                await bookProvider.deleteBook(book.id);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditBookPage()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
