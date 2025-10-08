import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/book.dart';

class DBHelper {
  static Database? _db;
  static const int _dbVersion = 2; // bump when schema changes

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'library.db');

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE books (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            author TEXT,
            genre TEXT,
            quantity INTEGER DEFAULT 1,
            available INTEGER DEFAULT 1
          )
        ''');

        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE,
            password TEXT,
            role TEXT
          )
        ''');

        // default admin account
        await db.insert('users', {
          'username': 'admin',
          'password': 'admin123',
          'role': 'admin',
        });
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // handle upgrade from older schema (e.g. version 1)
        if (oldVersion < 2) {
          // add columns if not present
          final info = await db.rawQuery("PRAGMA table_info(books)");
          final names = info.map((r) => r['name'] as String).toList();

          if (!names.contains('quantity')) {
            await db.execute('ALTER TABLE books ADD COLUMN quantity INTEGER DEFAULT 1');
          }
          if (!names.contains('available')) {
            await db.execute('ALTER TABLE books ADD COLUMN available INTEGER DEFAULT 1');
          }

          // if old table had isAvailable, migrate it into available
          if (names.contains('isAvailable')) {
            // set available to isAvailable (1 -> 1, 0 -> 0)
            await db.execute('UPDATE books SET available = CASE WHEN isAvailable = 1 THEN 1 ELSE 0 END');
            // Note: can't DROP column easily in SQLite; leaving isAvailable intact is fine.
          } else {
            // set available = quantity (for newly added column)
            await db.execute('UPDATE books SET available = quantity');
          }
        }
      },
    );
  }

  // ---------- BOOKS ----------
  static Future<int> insertBook(Book book) async {
    final db = await database;
    // ensure available is not greater than quantity
    if (book.available > book.quantity) book.available = book.quantity;
    return await db.insert('books', book.toMap());
  }

  static Future<List<Book>> getBooks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('books', orderBy: 'title COLLATE NOCASE');
    return maps.map((map) => Book.fromMap(map)).toList();
  }

  static Future<int> updateBook(Book book) async {
    final db = await database;
    if (book.available > book.quantity) book.available = book.quantity;
    return await db.update('books', book.toMap(), where: 'id = ?', whereArgs: [book.id]);
  }

  static Future<int> deleteBook(int id) async {
    final db = await database;
    return await db.delete('books', where: 'id = ?', whereArgs: [id]);
  }

  // Decrease available by 1 if available > 0
  static Future<bool> borrowBook(int id) async {
    final db = await database;
    final res = await db.query('books', where: 'id = ?', whereArgs: [id]);
    if (res.isEmpty) return false;
    final available = (res.first['available'] is int) ? res.first['available'] as int : int.tryParse('${res.first['available']}') ?? 0;
    final quantity = (res.first['quantity'] is int) ? res.first['quantity'] as int : int.tryParse('${res.first['quantity']}') ?? available;
    if (available <= 0) return false;
    final newAvailable = available - 1;
    await db.update('books', {'available': newAvailable}, where: 'id = ?', whereArgs: [id]);
    return true;
  }

  // Increase available by 1 if available < quantity
  static Future<bool> returnBook(int id) async {
    final db = await database;
    final res = await db.query('books', where: 'id = ?', whereArgs: [id]);
    if (res.isEmpty) return false;
    final available = (res.first['available'] is int) ? res.first['available'] as int : int.tryParse('${res.first['available']}') ?? 0;
    final quantity = (res.first['quantity'] is int) ? res.first['quantity'] as int : int.tryParse('${res.first['quantity']}') ?? available;
    if (available >= quantity) return false; // nothing to return
    final newAvailable = available + 1;
    await db.update('books', {'available': newAvailable}, where: 'id = ?', whereArgs: [id]);
    return true;
  }

  // ---------- USERS ----------
  static Future<Map<String, dynamic>?> loginUser(String username, String password) async {
    final db = await database;
    final res = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    if (res.isNotEmpty) return res.first;
    return null;
  }

  static Future<int> registerUser(String username, String password, String role) async {
    final db = await database;
    return await db.insert('users', {
      'username': username,
      'password': password,
      'role': role,
    });
  }
}
