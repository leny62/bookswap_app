import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import '../providers/swap_provider.dart';
import '../models/book_model.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';
import '../widgets/book_card.dart';
import '../widgets/common_widgets.dart';

class SelectBookForSwapScreen extends StatelessWidget {
  final BookModel requestedBook;

  const SelectBookForSwapScreen({
    super.key,
    required this.requestedBook,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final bookProvider = context.watch<BookProvider>();
    final swapProvider = context.watch<SwapProvider>();

    final currentUserId = authProvider.user?.uid ?? '';
    final currentUserName = authProvider.userModel?.displayName ?? 'Unknown';

    // Get user's available books
    final userAvailableBooks = bookProvider.userBooks
        .where((book) => book.status == BookStatus.available)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Your Book'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Requested book info
            Container(
              padding: const EdgeInsets.all(16),
              color: AppTheme.secondaryDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You want to swap for:',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textGray,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    requestedBook.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    'by ${requestedBook.author}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textGray,
                        ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Select a book from your listings to offer:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // User's books list
            Expanded(
              child: userAvailableBooks.isEmpty
                  ? EmptyState(
                      icon: Icons.book_outlined,
                      title: 'No books available',
                      subtitle:
                          'You need to have at least one available book to make a swap offer.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: userAvailableBooks.length,
                      itemBuilder: (context, index) {
                        final book = userAvailableBooks[index];
                        return BookCard(
                          book: book,
                          onTap: () async {
                            // Show confirmation dialog
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Confirm Swap Offer'),
                                content: Text(
                                  'You are offering "${book.title}" for "${requestedBook.title}". Continue?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    child: const Text('Confirm'),
                                  ),
                                ],
                              ),
                            );

                            if (confirm != true) return;
                            if (!context.mounted) return;

                            // Create swap offer
                            final success =
                                await swapProvider.createSwapOffer(
                              requestedBook: requestedBook,
                              offeredBook: book,
                              requesterId: currentUserId,
                              requesterName: currentUserName,
                            );

                            if (!context.mounted) return;

                            if (success) {
                              Navigator.of(context).pop();
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    AppConstants.swapOfferSentMessage,
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    swapProvider.errorMessage ??
                                        'Failed to create swap offer',
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: AppTheme.accentYellow,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
