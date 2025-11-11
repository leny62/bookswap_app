import 'dart:io';
import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';

class BookProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final StorageService _storageService = StorageService();

  List<BookModel> _allBooks = [];
  List<BookModel> _userBooks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<BookModel> get allBooks => _allBooks;
  List<BookModel> get userBooks => _userBooks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Stream all books
  void streamAllBooks() {
    _databaseService.streamAllBooks().listen((books) {
      _allBooks = books;
      notifyListeners();
    });
  }

  // Stream user's books
  void streamUserBooks(String userId) {
    _databaseService.streamUserBooks(userId).listen((books) {
      _userBooks = books;
      notifyListeners();
    });
  }

  // Get available books (excluding user's own and non-available books)
  List<BookModel> getAvailableBooks(String userId) {
    return _allBooks
        .where((book) =>
            book.ownerId != userId && book.status == BookStatus.available)
        .toList();
  }

  // Create a book
  Future<bool> createBook({
    required String title,
    required String author,
    required BookCondition condition,
    File? imageFile,
    required String ownerId,
    required String ownerName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Create a temporary book to get an ID
      final tempBook = BookModel(
        id: '',
        title: title,
        author: author,
        condition: condition,
        ownerId: ownerId,
        ownerName: ownerName,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Create the book first
      final bookId = await _databaseService.createBook(tempBook);

      // Upload image if provided
      String? imageUrl;
      if (imageFile != null) {
        imageUrl = await _storageService.uploadBookCover(imageFile, bookId);
      }

      // Update the book with image URL if uploaded
      if (imageUrl != null) {
        final updatedBook = tempBook.copyWith(id: bookId, imageUrl: imageUrl);
        await _databaseService.updateBook(updatedBook);
      }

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

  // Update a book
  Future<bool> updateBook({
    required BookModel book,
    File? newImageFile,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? imageUrl = book.imageUrl;

      // If new image is provided, upload it
      if (newImageFile != null) {
        // Delete old image if exists
        if (book.imageUrl != null) {
          await _storageService.deleteBookCover(book.imageUrl!);
        }
        imageUrl = await _storageService.uploadBookCover(newImageFile, book.id);
      }

      final updatedBook = book.copyWith(
        imageUrl: imageUrl,
        updatedAt: DateTime.now(),
      );

      await _databaseService.updateBook(updatedBook);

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

  // Delete a book
  Future<bool> deleteBook(BookModel book) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Delete image if exists
      if (book.imageUrl != null) {
        await _storageService.deleteBookCover(book.imageUrl!);
      }

      await _databaseService.deleteBook(book.id);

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

  // Get a single book
  Future<BookModel?> getBook(String bookId) async {
    try {
      return await _databaseService.getBook(bookId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
