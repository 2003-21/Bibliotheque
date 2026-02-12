import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/book_provider.dart';
import '../models/book_model.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class AddEditBookPage extends StatefulWidget {
  final BookModel? book;
  const AddEditBookPage({this.book, super.key});

  @override
  State<AddEditBookPage> createState() => _AddEditBookPageState();
}

class _AddEditBookPageState extends State<AddEditBookPage> {
  final titleController = TextEditingController();
  final authorController = TextEditingController();
  final isbnController = TextEditingController();
  final descController = TextEditingController();
  final pdfController = TextEditingController();
  String status = "to_read";
  File? image;

  @override
  void initState() {
    super.initState();
    if (widget.book != null) {
      titleController.text = widget.book!.title;
      authorController.text = widget.book!.author;
      isbnController.text = widget.book!.isbn ?? "";
      descController.text = widget.book!.description ?? "";
      pdfController.text = widget.book!.pdfPath ?? "";
      status = widget.book!.status;
    }
  }

  Future pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        image = File(picked.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = context.read<BookProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book != null ? "Modifier livre" : "Ajouter livre"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickImage,
              child: image != null
                  ? Image.file(image!, height: 150)
                  : widget.book?.coverImage != null
                      ? Image.network(widget.book!.coverImage!, height: 150)
                      : Container(
                          height: 150,
                          color: Colors.grey[300],
                          child: const Center(child: Text("Ajouter couverture")),
                        ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Titre"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: authorController,
              decoration: const InputDecoration(labelText: "Auteur"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: isbnController,
              decoration: const InputDecoration(labelText: "ISBN"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: "Description"),
              maxLines: 3,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: pdfController,
              decoration: const InputDecoration(labelText: "PDF URL (ou chemin)") ,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: status,
              items: const [
                DropdownMenuItem(value: "to_read", child: Text("À lire")),
                DropdownMenuItem(value: "reading", child: Text("En cours")),
                DropdownMenuItem(value: "completed", child: Text("Terminé")),
              ],
              onChanged: (value) {
                if (value != null) setState(() => status = value);
              },
              decoration: const InputDecoration(labelText: "Status"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50)),
              onPressed: () async {
                final auth = Provider.of<AuthProvider>(context, listen: false);
                final userId = auth.user?.id ?? 1;

                final newBook = BookModel(
                  id: widget.book?.id ?? 0,
                  userId: userId,
                  title: titleController.text,
                  author: authorController.text,
                  isbn: isbnController.text,
                  description: descController.text,
                  coverImage: widget.book?.coverImage,
                  pdfPath: pdfController.text.isNotEmpty ? pdfController.text : widget.book?.pdfPath,
                  status: status,
                );

                bool success;
                if (widget.book != null) {
                  success = await bookProvider.updateBook(widget.book!.id, newBook);
                } else {
                  success = await bookProvider.createBook(newBook);
                }

                if (success) {
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Erreur lors de l'opération")),
                  );
                }
              },
              child: Text(widget.book != null ? "Modifier" : "Ajouter"),
            ),
          ],
        ),
      ),
    );
  }
}
