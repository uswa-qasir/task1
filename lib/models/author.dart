import 'package:cloud_firestore/cloud_firestore.dart';

class Author {
  final String id;
  final String name;
  final String email;
  final String bio;
  final DateTime createdAt;

  Author({
    required this.id,
    required this.name,
    required this.email,
    required this.bio,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'bio': bio,
      'createdAt': createdAt,
    };
  }

  factory Author.fromMap(Map<String, dynamic> map, String id) {
    return Author(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      bio: map['bio'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
