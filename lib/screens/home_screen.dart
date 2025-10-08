import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/book.dart';
import 'add_book_screen.dart';
import 'book_detail_screen.dart';
import 'bulk_upload_screen.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> currentUser; // contains 'role' and other fields

  const HomeScreen({super.key, required this.currentUser});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Book> _books = [];
  List<Book> _filteredBooks = [];
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  String get role => widget.currentUser['role']?.toString() ?? 'user';

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final books = await DBHelper.getBooks();
    setState(() {
      _books = books;
      _applyFilter();
    });
  }

  void _applyFilter() {
    final q = _searchQuery.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filteredBooks = List.from(_books);
      } else {
        _filteredBooks = _books.where((book) {
          return book.title.toLowerCase().contains(q) ||
              book.author.toLowerCase().contains(q) ||
              book.genre.toLowerCase().contains(q);
        }).toList();
      }
    });
  }

  Future<void> _borrowBook(Book book) async {
    if (book.id == null) return;
    final ok = await DBHelper.borrowBook(book.id!);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Book issued successfully' : 'No copies available')),
    );
    await _loadBooks();
  }

  Future<void> _returnBook(Book book) async {
    if (book.id == null) return;
    final ok = await DBHelper.returnBook(book.id!);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Book returned successfully' : 'Nothing to return')),
    );
    await _loadBooks();
  }

  Future<void> _deleteBook(Book book) async {
    if (book.id == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete book'),
        content: Text('Delete "${book.title}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) {
      await DBHelper.deleteBook(book.id!);
      await _loadBooks();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Book deleted')));
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        controller: _searchController,
        onChanged: (v) {
          _searchQuery = v;
          _applyFilter();
        },
        decoration: InputDecoration(
          hintText: 'Search by title, author, genre',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              _searchQuery = '';
              _applyFilter();
            },
          )
              : null,
          border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: Text('GetLib 📚   (${role.toUpperCase()})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBooks,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              // Navigate back to login screen and clear stack
              Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(68),
          child: _buildSearchBar(),
        ),
      ),
      body: _filteredBooks.isEmpty
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.menu_book_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('No books found', style: TextStyle(fontSize: 16, color: Colors.grey)),
            if (isAdmin) ...[
              IconButton(
                icon: const Icon(Icons.upload_file),
                tooltip: "Bulk Upload",
                onPressed: () async {
                  final changed = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BulkUploadScreen()),
                  );
                  if (changed == true) _loadBooks();
                },
              ),
            ]
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _loadBooks,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: _filteredBooks.length,
          itemBuilder: (context, i) {
            final book = _filteredBooks[i];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                onTap: () async {
                  // open details and refresh if changed
                  final changed = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookDetailScreen(book: book, isAdmin: isAdmin),
                    ),
                  );
                  if (changed == true) _loadBooks();
                },
                title: Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${book.author} • ${book.genre}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // availability badge
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${book.available}/${book.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(book.available > 0 ? 'Available' : 'Not available',
                            style: TextStyle(color: book.available > 0 ? Colors.green : Colors.red, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(width: 8),
                    // actions differ by role
                    if (isAdmin) ...[
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => _deleteBook(book),
                        tooltip: 'Delete',
                      ),
                    ] else ...[
                      IconButton(
                        icon: Icon(
                          book.available > 0 ? Icons.library_books : Icons.block,
                          color: book.available > 0 ? Colors.blue : Colors.grey,
                        ),
                        onPressed: book.available > 0 ? () => _borrowBook(book) : null,
                        tooltip: book.available > 0 ? 'Borrow' : 'Not available',
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.keyboard_return),
                        onPressed: book.available < book.quantity ? () => _returnBook(book) : null,
                        tooltip: book.available < book.quantity ? 'Return' : 'Nothing to return',
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
        onPressed: () async {
          final changed = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const AddBookScreen()),
          );
          if (changed == true) _loadBooks();
        },
        child: const Icon(Icons.add),
      )
          : null,
    );
  }
}
