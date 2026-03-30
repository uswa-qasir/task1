import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  final String id;
  final String title;
  final String description;
  final String authorId;
  final String authorName;
  final int publishedYear;
  final String genre;
  final double price;
  final DateTime createdAt;

  Book({
    required this.id,
    required this.title,
    required this.description,
    required this.authorId,
    required this.authorName,
    required this.publishedYear,
    required this.genre,
    required this.price,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'authorId': authorId,
      'authorName': authorName,
      'publishedYear': publishedYear,
      'genre': genre,
      'price': price,
      'createdAt': createdAt,
    };
  }

  factory Book.fromMap(Map<String, dynamic> map, String id) {
    return Book(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      publishedYear: map['publishedYear'] ?? 0,
      genre: map['genre'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
