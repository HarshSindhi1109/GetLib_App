import 'package:flutter/material.dart';
import '../models/book.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap; // when user taps on book
  final VoidCallback? onToggleAvailability; // for admin toggle

  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
    this.onToggleAvailability,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        title: Text(
          book.title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Author: ${book.author}"),
            Text("Genre: ${book.genre}"),
            const SizedBox(height: 4),
            Text(
              book.isAvailable ? "Available ✅" : "Borrowed ❌",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: book.isAvailable ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
        trailing: onToggleAvailability != null
            ? IconButton(
          icon: Icon(
            book.isAvailable ? Icons.check_circle : Icons.cancel,
            color: book.isAvailable ? Colors.green : Colors.red,
          ),
          onPressed: onToggleAvailability,
        )
            : null,
        onTap: onTap,
      ),
    );
  }
}
