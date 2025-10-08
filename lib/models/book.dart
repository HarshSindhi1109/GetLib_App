class Book {
  int? id;
  String title;
  String author;
  String genre;
  int quantity;
  int available;

  Book({
    this.id,
    required this.title,
    required this.author,
    required this.genre,
    int? quantity,
    int? available,
  })  : quantity = quantity ?? 1,
        available = available ?? (quantity ?? 1);

  bool get isAvailable => available > 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'genre': genre,
      'quantity': quantity,
      'available': available,
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    final parsedQuantity = (map['quantity'] is int)
        ? map['quantity'] as int
        : int.tryParse('${map['quantity']}') ?? 1;

    final parsedAvailable = (map['available'] is int)
        ? map['available'] as int
        : int.tryParse('${map['available']}') ?? parsedQuantity;

    return Book(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      author: map['author'] as String? ?? '',
      genre: map['genre'] as String? ?? '',
      quantity: parsedQuantity,
      available: parsedAvailable,
    );
  }
}
