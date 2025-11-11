class AppConstants {
  // App Info
  static const String appName = 'BookSwap';
  static const String appTagline = 'Swap Your Books\nWith Other Students';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String booksCollection = 'books';
  static const String swapOffersCollection = 'swapOffers';
  static const String chatsCollection = 'chats';

  // Book Conditions
  static const List<String> bookConditions = [
    'New',
    'Like New',
    'Good',
    'Used',
  ];

  // Book Status
  static const List<String> bookStatuses = [
    'Available',
    'Pending',
    'Swapped',
  ];

  // Swap Status
  static const List<String> swapStatuses = [
    'Pending',
    'Accepted',
    'Rejected',
    'Cancelled',
  ];

  // Error Messages
  static const String genericErrorMessage = 'An error occurred. Please try again.';
  static const String networkErrorMessage = 'Please check your internet connection.';
  static const String authErrorMessage = 'Authentication failed. Please try again.';

  // Success Messages
  static const String bookCreatedMessage = 'Book listed successfully!';
  static const String bookUpdatedMessage = 'Book updated successfully!';
  static const String bookDeletedMessage = 'Book deleted successfully!';
  static const String swapOfferSentMessage = 'Swap offer sent successfully!';
  static const String swapOfferAcceptedMessage = 'Swap offer accepted!';
  static const String swapOfferRejectedMessage = 'Swap offer rejected!';
  static const String swapOfferCancelledMessage = 'Swap offer cancelled!';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxTitleLength = 100;
  static const int maxAuthorLength = 100;

  // Image
  static const double maxImageSizeMB = 5.0;
  static const int imageQuality = 85;

  // Pagination
  static const int booksPerPage = 20;
  static const int chatsPerPage = 20;

  // Time formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String dateTimeFormat = 'MMM dd, yyyy hh:mm a';
  static const String timeFormat = 'hh:mm a';
}
