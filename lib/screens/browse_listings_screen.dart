import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import '../utils/theme.dart';
import '../widgets/book_card.dart';
import '../widgets/common_widgets.dart';
import 'book_detail_screen.dart';

class BrowseListingsScreen extends StatelessWidget {
  const BrowseListingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final bookProvider = context.watch<BookProvider>();
    final currentUserId = authProvider.user?.uid ?? '';

    // Get available books (excluding user's own books)
    final availableBooks = bookProvider.getAvailableBooks(currentUserId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse Listings'),
      ),
      body: SafeArea(
        child: availableBooks.isEmpty
            ? EmptyState(
                icon: Icons.book,
                title: 'No books available',
                subtitle:
                    'There are no books available for swap at the moment. Check back later!',
              )
            : RefreshIndicator(
                onRefresh: () async {
                  // Refresh is handled automatically by the stream
                  await Future.delayed(const Duration(seconds: 1));
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: availableBooks.length,
                  itemBuilder: (context, index) {
                    final book = availableBooks[index];
                    return BookCard(
                      book: book,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BookDetailScreen(book: book),
                          ),
                        );
                      },
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: AppTheme.textGray,
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
