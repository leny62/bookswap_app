import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book_model.dart';
import '../models/swap_offer_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============== BOOKS ==============

  // Create a new book
  Future<String> createBook(BookModel book) async {
    try {
      final docRef = await _firestore.collection('books').add(book.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create book: $e');
    }
  }

  // Update a book
  Future<void> updateBook(BookModel book) async {
    try {
      await _firestore.collection('books').doc(book.id).update(book.toMap());
    } catch (e) {
      throw Exception('Failed to update book: $e');
    }
  }

  // Delete a book
  Future<void> deleteBook(String bookId) async {
    try {
      await _firestore.collection('books').doc(bookId).delete();
    } catch (e) {
      throw Exception('Failed to delete book: $e');
    }
  }

  // Get a single book
  Future<BookModel?> getBook(String bookId) async {
    try {
      final doc = await _firestore.collection('books').doc(bookId).get();
      if (doc.exists) {
        return BookModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get book: $e');
    }
  }

  // Stream all available books (for Browse Listings)
  Stream<List<BookModel>> streamAllBooks() {
    return _firestore
        .collection('books')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BookModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Stream user's books (for My Listings)
  Stream<List<BookModel>> streamUserBooks(String userId) {
    return _firestore
        .collection('books')
        .where('ownerId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BookModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // ============== SWAP OFFERS ==============

  // Create a swap offer
  Future<String> createSwapOffer(SwapOfferModel offer) async {
    try {
      // Create the swap offer
      final docRef =
          await _firestore.collection('swapOffers').add(offer.toMap());

      // Update the requested book status to pending
      await _firestore.collection('books').doc(offer.requestedBookId).update({
        'status': BookStatus.pending.displayName,
        'swapOfferId': docRef.id,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create swap offer: $e');
    }
  }

  // Update swap offer
  Future<void> updateSwapOffer(SwapOfferModel offer) async {
    try {
      await _firestore
          .collection('swapOffers')
          .doc(offer.id)
          .update(offer.toMap());
    } catch (e) {
      throw Exception('Failed to update swap offer: $e');
    }
  }

  // Accept swap offer
  Future<void> acceptSwapOffer(String offerId) async {
    try {
      final offerDoc =
          await _firestore.collection('swapOffers').doc(offerId).get();
      if (!offerDoc.exists) throw Exception('Swap offer not found');

      final offer = SwapOfferModel.fromMap(offerDoc.data()!, offerDoc.id);

      // Update swap offer status
      await _firestore.collection('swapOffers').doc(offerId).update({
        'status': SwapStatus.accepted.displayName,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Update both books to swapped status
      await _firestore.collection('books').doc(offer.requestedBookId).update({
        'status': BookStatus.swapped.displayName,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      await _firestore.collection('books').doc(offer.offeredBookId).update({
        'status': BookStatus.swapped.displayName,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to accept swap offer: $e');
    }
  }

  // Reject swap offer
  Future<void> rejectSwapOffer(String offerId) async {
    try {
      final offerDoc =
          await _firestore.collection('swapOffers').doc(offerId).get();
      if (!offerDoc.exists) throw Exception('Swap offer not found');

      final offer = SwapOfferModel.fromMap(offerDoc.data()!, offerDoc.id);

      // Update swap offer status
      await _firestore.collection('swapOffers').doc(offerId).update({
        'status': SwapStatus.rejected.displayName,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Reset requested book to available
      await _firestore.collection('books').doc(offer.requestedBookId).update({
        'status': BookStatus.available.displayName,
        'swapOfferId': null,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to reject swap offer: $e');
    }
  }

  // Cancel swap offer (by requester)
  Future<void> cancelSwapOffer(String offerId) async {
    try {
      final offerDoc =
          await _firestore.collection('swapOffers').doc(offerId).get();
      if (!offerDoc.exists) throw Exception('Swap offer not found');

      final offer = SwapOfferModel.fromMap(offerDoc.data()!, offerDoc.id);

      // Update swap offer status
      await _firestore.collection('swapOffers').doc(offerId).update({
        'status': SwapStatus.cancelled.displayName,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Reset requested book to available
      await _firestore.collection('books').doc(offer.requestedBookId).update({
        'status': BookStatus.available.displayName,
        'swapOfferId': null,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to cancel swap offer: $e');
    }
  }

  // Stream user's swap offers (sent)
  Stream<List<SwapOfferModel>> streamSentSwapOffers(String userId) {
    return _firestore
        .collection('swapOffers')
        .where('requesterId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => SwapOfferModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Stream user's swap offers (received)
  Stream<List<SwapOfferModel>> streamReceivedSwapOffers(String userId) {
    return _firestore
        .collection('swapOffers')
        .where('ownerId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => SwapOfferModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Get swap offer by ID
  Future<SwapOfferModel?> getSwapOffer(String offerId) async {
    try {
      final doc = await _firestore.collection('swapOffers').doc(offerId).get();
      if (doc.exists) {
        return SwapOfferModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get swap offer: $e');
    }
  }
}
