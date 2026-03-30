import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:crud/models/author.dart';

class AuthorService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionName = 'authors';

  // Create author profile
  Future<bool> createAuthor(Author author) async {
    try {
      await _firestore
          .collection(collectionName)
          .doc(author.id)
          .set(author.toMap());
      return true;
    } catch (e) {
      print('Error creating author: $e');
      return false;
    }
  }

  // Get author by ID
  Future<Author?> getAuthorById(String authorId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(collectionName)
          .doc(authorId)
          .get();
      if (doc.exists) {
        return Author.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Error getting author: $e');
      return null;
    }
  }

  // Get all authors
  Stream<List<Author>> getAllAuthors() {
    return _firestore
        .collection(collectionName)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Author.fromMap(doc.data(), doc.id);
          }).toList();
        });
  }

  // Update author
  Future<bool> updateAuthor(Author author) async {
    try {
      await _firestore
          .collection(collectionName)
          .doc(author.id)
          .update(author.toMap());
      return true;
    } catch (e) {
      print('Error updating author: $e');
      return false;
    }
  }
}
