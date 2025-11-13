import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/swap_provider.dart';
import '../providers/book_provider.dart';
import '../models/swap_offer_model.dart';
import '../utils/theme.dart';
import '../utils/date_time_helper.dart';
import '../widgets/common_widgets.dart';

class SwapOffersScreen extends StatefulWidget {
  const SwapOffersScreen({super.key});

  @override
  State<SwapOffersScreen> createState() => _SwapOffersScreenState();
}

class _SwapOffersScreenState extends State<SwapOffersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Swap Offers'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Received'),
            Tab(text: 'Sent'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _ReceivedOffersTab(),
          _SentOffersTab(),
        ],
      ),
    );
  }
}

class _ReceivedOffersTab extends StatelessWidget {
  const _ReceivedOffersTab();

  @override
  Widget build(BuildContext context) {
    final swapProvider = context.watch<SwapProvider>();
    final receivedOffers = swapProvider.receivedOffers;

    if (receivedOffers.isEmpty) {
      return const EmptyState(
        icon: Icons.swap_horiz,
        title: 'No swap offers',
        subtitle: 'You haven\'t received any swap offers yet.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: receivedOffers.length,
      itemBuilder: (context, index) {
        final offer = receivedOffers[index];
        return _SwapOfferCard(
          offer: offer,
          isReceived: true,
        );
      },
    );
  }
}

class _SentOffersTab extends StatelessWidget {
  const _SentOffersTab();

  @override
  Widget build(BuildContext context) {
    final swapProvider = context.watch<SwapProvider>();
    final sentOffers = swapProvider.sentOffers;

    if (sentOffers.isEmpty) {
      return const EmptyState(
        icon: Icons.swap_horiz,
        title: 'No swap offers',
        subtitle: 'You haven\'t sent any swap offers yet.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sentOffers.length,
      itemBuilder: (context, index) {
        final offer = sentOffers[index];
        return _SwapOfferCard(
          offer: offer,
          isReceived: false,
        );
      },
    );
  }
}

class _SwapOfferCard extends StatelessWidget {
  final SwapOfferModel offer;
  final bool isReceived;

  const _SwapOfferCard({
    required this.offer,
    required this.isReceived,
  });

  @override
  Widget build(BuildContext context) {
    final bookProvider = context.watch<BookProvider>();

    return FutureBuilder(
      future: Future.wait([
        bookProvider.getBook(offer.requestedBookId),
        bookProvider.getBook(offer.offeredBookId),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Card(
            margin: EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final requestedBook = snapshot.data![0];
        final offeredBook = snapshot.data![1];

        if (requestedBook == null || offeredBook == null) {
          return const SizedBox.shrink();
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(offer.status).withValues(alpha: 0.2),
                        border: Border.all(
                          color: _getStatusColor(offer.status),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        offer.status.displayName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _getStatusColor(offer.status),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      DateTimeHelper.getRelativeTime(offer.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Offer details
                Text(
                  isReceived
                      ? '${offer.requesterName} wants to swap'
                      : 'You offered to swap',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textGray,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Their book:',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textGray,
                                    ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            offeredBook.title,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'by ${offeredBook.author}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textGray,
                                    ),
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons.swap_horiz,
                        color: AppTheme.accentYellow,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your book:',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textGray,
                                    ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            requestedBook.title,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'by ${requestedBook.author}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textGray,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                // Action buttons
                if (offer.status == SwapStatus.pending) ...[
                  const SizedBox(height: 16),
                  if (isReceived)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _rejectOffer(context, offer.id),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                            ),
                            child: const Text('Reject'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _acceptOffer(context, offer.id),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentYellow,
                              foregroundColor: AppTheme.primaryDark,
                            ),
                            child: const Text('Accept'),
                          ),
                        ),
                      ],
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => _cancelOffer(context, offer.id),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                        child: const Text('Cancel Offer'),
                      ),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getStatusColor(SwapStatus status) {
    switch (status) {
      case SwapStatus.pending:
        return Colors.orange;
      case SwapStatus.accepted:
        return Colors.green;
      case SwapStatus.rejected:
        return Colors.red;
      case SwapStatus.cancelled:
        return Colors.grey;
    }
  }

  void _acceptOffer(BuildContext context, String offerId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Accept Swap Offer'),
        content: const Text(
          'Are you sure you want to accept this swap offer? Both books will be marked as swapped.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Accept'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    final swapProvider = context.read<SwapProvider>();
    final success = await swapProvider.acceptSwapOffer(offerId);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Swap offer accepted!'
              : swapProvider.errorMessage ?? 'Failed to accept offer',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  void _rejectOffer(BuildContext context, String offerId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Swap Offer'),
        content: const Text(
          'Are you sure you want to reject this swap offer?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    final swapProvider = context.read<SwapProvider>();
    final success = await swapProvider.rejectSwapOffer(offerId);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Swap offer rejected'
              : swapProvider.errorMessage ?? 'Failed to reject offer',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  void _cancelOffer(BuildContext context, String offerId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Swap Offer'),
        content: const Text(
          'Are you sure you want to cancel this swap offer?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    final swapProvider = context.read<SwapProvider>();
    final success = await swapProvider.cancelSwapOffer(offerId);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Swap offer cancelled'
              : swapProvider.errorMessage ?? 'Failed to cancel offer',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }
}
