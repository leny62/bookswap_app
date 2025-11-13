import 'package:flutter/material.dart';
import '../models/swap_offer_model.dart';
import '../models/book_model.dart';
import '../services/database_service.dart';
import '../services/chat_service.dart';

class SwapProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final ChatService _chatService = ChatService();

  List<SwapOfferModel> _sentOffers = [];
  List<SwapOfferModel> _receivedOffers = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SwapOfferModel> get sentOffers => _sentOffers;
  List<SwapOfferModel> get receivedOffers => _receivedOffers;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Stream sent swap offers
  void streamSentOffers(String userId) {
    _databaseService.streamSentSwapOffers(userId).listen((offers) {
      _sentOffers = offers;
      notifyListeners();
    });
  }

  // Stream received swap offers
  void streamReceivedOffers(String userId) {
    _databaseService.streamReceivedSwapOffers(userId).listen((offers) {
      _receivedOffers = offers;
      notifyListeners();
    });
  }

  // Create a swap offer
  Future<bool> createSwapOffer({
    required BookModel requestedBook,
    required BookModel offeredBook,
    required String requesterId,
    required String requesterName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Check if the requested book is available
      if (requestedBook.status != BookStatus.available) {
        _errorMessage = 'This book is no longer available for swap';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Check if the offered book is available
      if (offeredBook.status != BookStatus.available) {
        _errorMessage = 'Your book is not available for swap';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final offer = SwapOfferModel(
        id: '',
        requestedBookId: requestedBook.id,
        offeredBookId: offeredBook.id,
        requesterId: requesterId,
        requesterName: requesterName,
        ownerId: requestedBook.ownerId,
        ownerName: requestedBook.ownerName,
        status: SwapStatus.pending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final offerId = await _databaseService.createSwapOffer(offer);

      // Ensure a chat thread exists so both users can coordinate immediately.
      await _chatService.createOrGetChat(
        currentUserId: requesterId,
        currentUserName: requesterName,
        otherUserId: requestedBook.ownerId,
        otherUserName: requestedBook.ownerName,
        swapOfferId: offerId,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Accept swap offer
  Future<bool> acceptSwapOffer(String offerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _databaseService.acceptSwapOffer(offerId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Reject swap offer
  Future<bool> rejectSwapOffer(String offerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _databaseService.rejectSwapOffer(offerId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Cancel swap offer
  Future<bool> cancelSwapOffer(String offerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _databaseService.cancelSwapOffer(offerId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Get pending offers count
  int getPendingOffersCount() {
    return _receivedOffers
        .where((offer) => offer.status == SwapStatus.pending)
        .length;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
