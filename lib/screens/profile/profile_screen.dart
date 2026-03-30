import 'package:crud/models/author.dart';
import 'package:crud/screens/books/add_edit_book_screen.dart';
import 'package:crud/services/auth_service.dart';
import 'package:crud/services/author_service.dart';
import 'package:crud/services/book_service.dart';
import 'package:crud/widgets/%20book_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final currentUser = authService.getCurrentUser();

    if (currentUser == null) {
      return const Center(child: Text('Not logged in'));
    }

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  currentUser.displayName ?? 'Unknown',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  currentUser.email ?? 'No email',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                const TabBar(
                  tabs: [
                    Tab(text: 'My Books'),
                    Tab(text: 'Profile Info'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _MyBooksTab(authorId: currentUser.uid),
                _ProfileInfoTab(userId: currentUser.uid),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MyBooksTab extends StatelessWidget {
  final String authorId;

  const _MyBooksTab({required this.authorId});

  @override
  Widget build(BuildContext context) {
    final bookService = BookService();

    return StreamBuilder(
      stream: bookService.getBooksByAuthor(authorId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final books = snapshot.data ?? [];

        if (books.isEmpty) {
          return const Center(child: Text('No books published yet'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: books.length,
          itemBuilder: (context, index) {
            final book = books[index];
            return BookCard(
              book: book,
              isOwner: true,
              onEdit: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddEditBookScreen(book: book),
                  ),
                );
              },
              onDelete: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Book'),
                    content: const Text(
                      'Are you sure you want to delete this book?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  await bookService.deleteBook(book.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Book deleted')),
                    );
                  }
                }
              },
            );
          },
        );
      },
    );
  }
}

class _ProfileInfoTab extends StatefulWidget {
  final String userId;

  const _ProfileInfoTab({required this.userId});

  @override
  State<_ProfileInfoTab> createState() => _ProfileInfoTabState();
}

class _ProfileInfoTabState extends State<_ProfileInfoTab> {
  final _bioController = TextEditingController();
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAuthorInfo();
  }

  Future<void> _loadAuthorInfo() async {
    final authorService = AuthorService();
    final author = await authorService.getAuthorById(widget.userId);
    if (author != null && mounted) {
      _bioController.text = author.bio;
    }
  }

  Future<void> _updateBio() async {
    setState(() => _isLoading = true);

    final authorService = AuthorService();
    final currentUser = Provider.of<AuthService>(
      context,
      listen: false,
    ).getCurrentUser();

    if (currentUser != null) {
      final author = await authorService.getAuthorById(widget.userId);
      if (author != null) {
        final updatedAuthor = Author(
          id: author.id,
          name: author.name,
          email: author.email,
          bio: _bioController.text.trim(),
          createdAt: author.createdAt,
        );
        await authorService.updateAuthor(updatedAuthor);
      }
    }

    setState(() {
      _isLoading = false;
      _isEditing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (!_isEditing)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bio',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _bioController.text.isEmpty
                          ? 'No bio added yet'
                          : _bioController.text,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          setState(() => _isEditing = true);
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit Bio'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Edit Bio',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _bioController,
                      decoration: const InputDecoration(
                        labelText: 'Bio',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 5,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            setState(() => _isEditing = false);
                            _loadAuthorInfo();
                          },
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _updateBio,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Save'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
