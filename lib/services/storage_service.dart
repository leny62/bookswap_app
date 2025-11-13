import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  
  // Flag to enable/disable cloud storage (set to false to work without Firebase Storage)
  static const bool useCloudStorage = false;

  // Upload book cover image
  Future<String?> uploadBookCover(File imageFile, String bookId) async {
    // If cloud storage is disabled, return a placeholder
    if (!useCloudStorage) {
      return 'local://placeholder'; // Placeholder URL indicating local-only mode
    }
    
    try {
      final String fileName = 'book_covers/$bookId/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final Reference ref = _storage.ref().child(fileName);
      
      final UploadTask uploadTask = ref.putFile(imageFile);
      final TaskSnapshot snapshot = await uploadTask;
      
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  // Delete book cover image
  Future<void> deleteBookCover(String imageUrl) async {
    // If cloud storage is disabled or using placeholder, skip deletion
    if (!useCloudStorage || imageUrl.startsWith('local://')) {
      return;
    }
    
    try {
      final Reference ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      // Image might not exist, we can ignore this error
      debugPrint('Error deleting image: $e');
    }
  }

  // Upload profile picture (for future use)
  Future<String?> uploadProfilePicture(File imageFile, String userId) async {
    // If cloud storage is disabled, return a placeholder
    if (!useCloudStorage) {
      return 'local://placeholder';
    }
    
    try {
      final String fileName = 'profile_pictures/$userId.jpg';
      final Reference ref = _storage.ref().child(fileName);
      
      final UploadTask uploadTask = ref.putFile(imageFile);
      final TaskSnapshot snapshot = await uploadTask;
      
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload profile picture: $e');
    }
  }
}
