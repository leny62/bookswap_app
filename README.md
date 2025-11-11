# BookSwap App 📚

A full-featured mobile marketplace application where students can list textbooks they wish to exchange and initiate swap offers with other users.

## 🎉 No Billing Required!

**This app works WITHOUT Firebase Storage billing!** If Firebase asks for a $50 prepayment, you can skip it - books will display with professional placeholder icons instead of uploaded images.

## Features ✨

### Authentication
- ✅ Email/Password authentication with Firebase Auth
- ✅ Email verification system
- ✅ User profile management

### Book Listings (CRUD)
- ✅ Create book listings with title, author, condition
- ✅ Browse all available books
- ✅ View detailed book information
- ✅ Edit existing listings
- ✅ Delete listings
- ⚠️ Cover images (optional - requires Firebase Storage billing)

### Swap Functionality
- ✅ Initiate swap offers between users
- ✅ Accept/reject swap offers
- ✅ Real-time status updates (Available, Pending, Swapped)
- ✅ Track sent and received offers
- ✅ Automatic book status management

### Chat System (Bonus)
- ✅ Real-time messaging between users
- ✅ Chat history
- ✅ Message timestamps
- ✅ Unread message indicators
- ✅ Chat associated with swap offers

### State Management
- ✅ Provider for reactive state management
- ✅ Real-time Firebase Firestore sync
- ✅ Automatic UI updates

### Navigation
- ✅ Bottom navigation bar with 4 screens:
  - Home (Browse Listings)
  - My Listings
  - Chats
  - Settings

### Settings
- ✅ User profile display
- ✅ Notification preferences toggle
- ✅ Email updates toggle
- ✅ Sign out functionality

## Tech Stack 🛠️

- **Frontend**: Flutter 3.8.0+
- **Backend**: Firebase
  - Firebase Authentication (Required)
  - Cloud Firestore (Required)
  - Firebase Storage (Optional - can skip if billing not available)
- **State Management**: Provider
- **Image Handling**: image_picker
- **Date Formatting**: intl

## Quick Start 🚀

### Option A: With Firebase Storage (requires billing)

### Option B: Without Firebase Storage (FREE - No billing needed!)


## Firebase Setup 🔥

### Step 1: Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Name your project (e.g., "BookSwap")
4. Follow the setup wizard

### Step 2: Enable Authentication

1. In Firebase Console, go to **Authentication**
2. Click "Get Started"
3. Enable **Email/Password** sign-in method
4. Click "Save"

### Step 3: Create Firestore Database

1. Go to **Firestore Database**
2. Click "Create database"
3. Choose **Start in test mode** (for development)
4. Select a location close to you
5. Click "Enable"

### Step 4: Set Up Firestore Security Rules

Replace the default rules with:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Books collection
    match /books/{bookId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        request.auth.uid == resource.data.ownerId;
    }
    
    // Swap offers collection
    match /swapOffers/{offerId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
        (request.auth.uid == resource.data.requesterId || 
         request.auth.uid == resource.data.ownerId);
      allow delete: if request.auth != null && 
        request.auth.uid == resource.data.requesterId;
    }
    
    // Chats collection
    match /chats/{chatId} {
      allow read, write: if request.auth != null && 
        request.auth.uid in resource.data.participantIds;
      
      match /messages/{messageId} {
        allow read, write: if request.auth != null;
      }
    }
  }
}
```

### Step 5: Set Up Firebase Storage

1. Go to **Storage**
2. Click "Get Started"
3. Choose **Start in test mode**
4. Click "Done"

### Step 6: Configure Storage Security Rules

Replace with:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /book_covers/{bookId}/{fileName} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    
    match /profile_pictures/{userId}/{fileName} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### Step 7: Add Firebase to Your Flutter App

#### For Android:

1. In Firebase Console, click the Android icon
2. Enter your package name (found in `android/app/build.gradle.kts`)
   - Default: `com.example.bookswap_app`
3. Download `google-services.json`
4. Place it in `android/app/` directory
5. Follow the SDK setup instructions

#### For iOS:

1. Click the iOS icon in Firebase Console
2. Enter your bundle ID (found in `ios/Runner.xcodeproj`)
   - Default: `com.example.bookswapApp`
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/` directory
5. Follow the SDK setup instructions

## Installation 📱

### Prerequisites

- Flutter SDK (3.8.0 or higher)
- Dart SDK
- Android Studio / Xcode (for emulators)
- Firebase CLI (optional but recommended)

### Steps

1. **Clone the repository** (or navigate to project directory)

```bash
cd bookswap_app
```

2. **Install dependencies**

```bash
flutter pub get
```

3. **Configure Firebase** (follow Firebase Setup section above)

4. **Run the app**

```bash
flutter run
```

## Project Structure 📁

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── user_model.dart
│   ├── book_model.dart
│   ├── swap_offer_model.dart
│   └── chat_message_model.dart
├── providers/                # State management
│   ├── auth_provider.dart
│   ├── book_provider.dart
│   ├── swap_provider.dart
│   └── chat_provider.dart
├── services/                 # Firebase services
│   ├── auth_service.dart
│   ├── database_service.dart
│   ├── storage_service.dart
│   └── chat_service.dart
├── screens/                  # UI screens
│   ├── sign_in_screen.dart
│   ├── sign_up_screen.dart
│   ├── email_verification_screen.dart
│   ├── home_navigation_screen.dart
│   ├── browse_listings_screen.dart
│   ├── my_listings_screen.dart
│   ├── post_book_screen.dart
│   ├── book_detail_screen.dart
│   ├── select_book_for_swap_screen.dart
│   ├── chats_screen.dart
│   ├── chat_detail_screen.dart
│   └── settings_screen.dart
├── widgets/                  # Reusable widgets
│   ├── book_card.dart
│   ├── custom_button.dart
│   ├── custom_text_field.dart
│   └── common_widgets.dart
└── utils/                    # Utilities
    ├── theme.dart
    ├── constants.dart
    └── date_time_helper.dart
```

## Usage Guide 📖

### For Users

1. **Sign Up**: Create an account with email and password
2. **Verify Email**: Check your email and click the verification link
3. **Browse Books**: View all available books from other students
4. **Post a Book**: Add your textbooks with details and photos
5. **Make Swap Offers**: Select books you want and offer your books in return
6. **Chat**: Message other users about swaps
7. **Manage Settings**: Update notification preferences

### For Developers

#### Adding a New Feature

1. Create model in `models/`
2. Add service methods in `services/`
3. Create provider in `providers/`
4. Build UI in `screens/`
5. Connect with Provider in main.dart

#### Testing

```bash
flutter test
```

## Firestore Data Structure 🗄️

### Users Collection
```json
{
  "uid": "string",
  "email": "string",
  "displayName": "string",
  "emailVerified": "boolean",
  "createdAt": "timestamp",
  "notificationEnabled": "boolean",
  "emailUpdatesEnabled": "boolean"
}
```

### Books Collection
```json
{
  "id": "string",
  "title": "string",
  "author": "string",
  "condition": "New|Like New|Good|Used",
  "imageUrl": "string",
  "ownerId": "string",
  "ownerName": "string",
  "createdAt": "timestamp",
  "updatedAt": "timestamp",
  "status": "Available|Pending|Swapped",
  "swapOfferId": "string?"
}
```

### Swap Offers Collection
```json
{
  "id": "string",
  "requestedBookId": "string",
  "offeredBookId": "string",
  "requesterId": "string",
  "requesterName": "string",
  "ownerId": "string",
  "ownerName": "string",
  "status": "Pending|Accepted|Rejected|Cancelled",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### Chats Collection
```json
{
  "id": "string",
  "participantIds": ["string", "string"],
  "participantNames": ["string", "string"],
  "swapOfferId": "string?",
  "lastMessage": "string",
  "lastMessageTime": "timestamp",
  "unreadCount": "number"
}
```

## Troubleshooting 🔧

### Common Issues

1. **Firebase not initialized**
   - Make sure `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) is in the correct location
   - Run `flutter clean` and `flutter pub get`

2. **Email verification not sending**
   - Check Firebase Console > Authentication > Templates
   - Verify email settings in Firebase

3. **Images not uploading**
   - Check Firebase Storage rules
   - Verify internet connection
   - Ensure proper permissions in AndroidManifest.xml / Info.plist

4. **Build errors**
   - Update Flutter: `flutter upgrade`
   - Clean build: `flutter clean`
   - Check dependencies: `flutter pub get`

## Contributing 🤝

This is an educational project. Feel free to:
- Report bugs
- Suggest improvements
- Fork and create pull requests

## License 📄

This project is created for educational purposes.

## Contact 📧

For questions or support, please reach out to your instructor.

---

**Happy Coding! 🚀**
