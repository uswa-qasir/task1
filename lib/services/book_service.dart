// import 'package:cloud_firestore/cloud_firestore.dart';

// import 'package:crud/models/book.dart';

// class BookService {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final String collectionName = 'books';

//   // Add book
//   Future<bool> addBook(Book book) async {
//     try {
//       await _firestore
//           .collection(collectionName)
//           .doc(book.id)
//           .set(book.toMap());
//       return true;
//     } catch (e) {
//       print('Error adding book: $e');
//       return false;
//     }
//   }

//   // Get all books
//   Stream<List<Book>> getAllBooks() {
//     return _firestore
//         .collection(collectionName)
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snapshot) {
//           return snapshot.docs.map((doc) {
//             return Book.fromMap(doc.data(), doc.id);
//           }).toList();
//         });
//   }

//   // Get books by author
//   Stream<List<Book>> getBooksByAuthor(String authorId) {
//     return _firestore
//         .collection(collectionName)
//         .where('authorId', isEqualTo: authorId)
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snapshot) {
//           return snapshot.docs.map((doc) {
//             return Book.fromMap(doc.data(), doc.id);
//           }).toList();
//         });
//   }

//   // Update book
//   Future<bool> updateBook(Book book) async {
//     try {
//       await _firestore
//           .collection(collectionName)
//           .doc(book.id)
//           .update(book.toMap());
//       return true;
//     } catch (e) {
//       print('Error updating book: $e');
//       return false;
//     }
//   }

//   // Delete book
//   Future<bool> deleteBook(String bookId) async {
//     try {
//       await _firestore.collection(collectionName).doc(bookId).delete();
//       return true;
//     } catch (e) {
//       print('Error deleting book: $e');
//       return false;
//     }
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:crud/models/book.dart';

class BookService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionName = 'books';

  // Add book
  Future<bool> addBook(Book book) async {
    try {
      await _firestore
          .collection(collectionName)
          .doc(book.id)
          .set(book.toMap());
      return true;
    } catch (e) {
      print('Error adding book: $e');
      return false;
    }
  }

  // Get all books - NO orderBy in query, sort in memory
  Stream<List<Book>> getAllBooks() {
    return _firestore.collection(collectionName).snapshots().map((snapshot) {
      var books = snapshot.docs.map((doc) {
        return Book.fromMap(doc.data(), doc.id);
      }).toList();
      // Sort in memory after fetching
      books.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return books;
    });
  }

  // Get books by author - NO orderBy in query, sort in memory
  Stream<List<Book>> getBooksByAuthor(String authorId) {
    return _firestore
        .collection(collectionName)
        .where('authorId', isEqualTo: authorId)
        .snapshots()
        .map((snapshot) {
          var books = snapshot.docs.map((doc) {
            return Book.fromMap(doc.data(), doc.id);
          }).toList();
          // Sort in memory after fetching
          books.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return books;
        });
  }

  // Update book
  Future<bool> updateBook(Book book) async {
    try {
      await _firestore
          .collection(collectionName)
          .doc(book.id)
          .update(book.toMap());
      return true;
    } catch (e) {
      print('Error updating book: $e');
      return false;
    }
  }

  // Delete book
  Future<bool> deleteBook(String bookId) async {
    try {
      await _firestore.collection(collectionName).doc(bookId).delete();
      return true;
    } catch (e) {
      print('Error deleting book: $e');
      return false;
    }
  }
}
