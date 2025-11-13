import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/book_model.dart';
import '../utils/theme.dart';
import '../utils/date_time_helper.dart';
import '../widgets/custom_button.dart';
import '../widgets/book_placeholder_image.dart';
import 'select_book_for_swap_screen.dart';
import 'post_book_screen.dart';

class BookDetailScreen extends StatelessWidget {
  final BookModel book;
  final bool isOwner;

  const BookDetailScreen({
    super.key,
    required this.book,
    this.isOwner = false,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final currentUserId = authProvider.user?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Details'),
        actions: isOwner
            ? [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PostBookScreen(book: book),
                      ),
                    );
                  },
                ),
              ]
            : null,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Book cover
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              child: SizedBox(
                height: 300,
                child: _buildDetailCoverImage(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    book.title,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  // Author
                  Row(
                    children: [
                      const Icon(
                        Icons.person,
                        size: 20,
                        color: AppTheme.textGray,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          book.author,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppTheme.textGray,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Owner
                  Row(
                    children: [
                      const Icon(
                        Icons.account_circle,
                        size: 20,
                        color: AppTheme.textGray,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Listed by ${book.ownerName}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Date
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 20,
                        color: AppTheme.textGray,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateTimeHelper.formatDate(book.createdAt),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Condition badge
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.getConditionColor(
                            book.condition.displayName,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          book.condition.displayName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.getStatusColor(
                            book.status.displayName,
                          ).withValues(alpha: 0.2),
                          border: Border.all(
                            color: AppTheme.getStatusColor(
                              book.status.displayName,
                            ),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          book.status.displayName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.getStatusColor(
                              book.status.displayName,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Swap button (only for non-owners and available books)
                  if (!isOwner &&
                      book.ownerId != currentUserId &&
                      book.status == BookStatus.available)
                    CustomButton(
                      text: 'Swap',
                      icon: Icons.swap_horiz,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SelectBookForSwapScreen(
                              requestedBook: book,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCoverImage() {
    final imageUrl = book.imageUrl;
    final hasValidUrl = imageUrl != null &&
        imageUrl.isNotEmpty &&
        !imageUrl.startsWith('local://');

    if (hasValidUrl) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const BookPlaceholderImage(
          height: 300,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
        ),
      );
    }

    return const BookPlaceholderImage(
      height: 300,
      borderRadius: BorderRadius.only(
        bottomLeft: Radius.circular(16),
        bottomRight: Radius.circular(16),
      ),
    );
  }
}
