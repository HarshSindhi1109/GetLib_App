import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/book.dart';

class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _genreController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');

  void _saveBook() async {
    if (_formKey.currentState!.validate()) {
      final int quantity = int.tryParse(_quantityController.text.trim()) ?? 1;

      final book = Book(
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        genre: _genreController.text.trim(),
        quantity: quantity,
        available: quantity,
      );

      await DBHelper.insertBook(book);
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _genreController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Book")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Title"),
                validator: (value) => (value == null || value.trim().isEmpty) ? "Enter title" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(labelText: "Author"),
                validator: (value) => (value == null || value.trim().isEmpty) ? "Enter author" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _genreController,
                decoration: const InputDecoration(labelText: "Genre"),
                validator: (value) => (value == null || value.trim().isEmpty) ? "Enter genre" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Quantity"),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Enter quantity";
                  final n = int.tryParse(value);
                  if (n == null || n <= 0) return "Enter a valid number";
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveBook,
                child: const Text("Save Book"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
