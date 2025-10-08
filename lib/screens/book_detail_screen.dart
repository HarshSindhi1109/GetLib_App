import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/book.dart';

class BookDetailScreen extends StatefulWidget {
  final Book book;
  final bool isAdmin;

  const BookDetailScreen({
    super.key,
    required this.book,
    required this.isAdmin,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late Book book;

  @override
  void initState() {
    super.initState();
    book = widget.book;
  }

  Future<void> _borrow() async {
    if (book.id == null) return;
    final ok = await DBHelper.borrowBook(book.id!);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Issued successfully' : 'No copies available')));
    if (ok) {
      setState(() => book.available = book.available - 1);
    }
  }

  Future<void> _return() async {
    if (book.id == null) return;
    final ok = await DBHelper.returnBook(book.id!);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Returned successfully' : 'Nothing to return')));
    if (ok) {
      setState(() => book.available = book.available + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canBorrow = book.available > 0;
    final canReturn = book.available < book.quantity;

    return Scaffold(
      appBar: AppBar(
        title: Text(book.title),
        actions: [
          if (widget.isAdmin)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                // optional: navigate to an edit screen (not implemented here)
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(book.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Author: ${book.author}', style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 8),
          Text('Genre: ${book.genre}', style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 12),
          Text('Available: ${book.available} / ${book.quantity}', style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 8),
          Text(book.available > 0 ? 'Copies available' : 'Currently not available',
              style: TextStyle(fontSize: 14, color: book.available > 0 ? Colors.green : Colors.red)),
          const Spacer(),
          // Admins can't borrow/return in this simplified flow:
          if (!widget.isAdmin) ...[
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: canBorrow ? _borrow : null,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Text('Borrow', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: canReturn ? _return : null,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Text('Return', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ),
              ],
            )
          ] else ...[
            // admin view footer
            ElevatedButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Close'),
            )
          ],
        ]),
      ),
    );
  }

  @override
  void dispose() {
    // when leaving propagate that data may have changed
    Navigator.pop(context, true);
    super.dispose();
  }
}
