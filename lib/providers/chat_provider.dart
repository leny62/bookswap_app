import 'package:flutter/material.dart';
import '../models/chat_message_model.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();

  List<ChatModel> _userChats = [];
  List<ChatMessageModel> _currentChatMessages = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ChatModel> get userChats => _userChats;
  List<ChatMessageModel> get currentChatMessages => _currentChatMessages;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Stream user's chats
  void streamUserChats(String userId) {
    _chatService.streamUserChats(userId).listen((chats) {
      _userChats = chats;
      notifyListeners();
    });
  }

  // Stream messages for a specific chat
  void streamMessages(String chatId) {
    _chatService.streamMessages(chatId).listen((messages) {
      _currentChatMessages = messages;
      notifyListeners();
    });
  }

  // Create or get a chat
  Future<String?> createOrGetChat({
    required String currentUserId,
    required String currentUserName,
    required String otherUserId,
    required String otherUserName,
    String? swapOfferId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final chatId = await _chatService.createOrGetChat(
        currentUserId: currentUserId,
        currentUserName: currentUserName,
        otherUserId: otherUserId,
        otherUserName: otherUserName,
        swapOfferId: swapOfferId,
      );

      _isLoading = false;
      notifyListeners();
      return chatId;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Send a message
  Future<bool> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String message,
  }) async {
    try {
      await _chatService.sendMessage(
        chatId: chatId,
        senderId: senderId,
        senderName: senderName,
        message: message,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Get a chat
  Future<ChatModel?> getChat(String chatId) async {
    try {
      return await _chatService.getChat(chatId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String chatId, String userId) async {
    try {
      await _chatService.markMessagesAsRead(chatId, userId);
    } catch (e) {
      debugPrint('Error marking messages as read: $e');
    }
  }

  // Get unread messages count
  int getUnreadMessagesCount(String userId) {
    return _userChats.fold(0, (sum, chat) {
      if (chat.participantIds.contains(userId)) {
        return sum + chat.unreadCount;
      }
      return sum;
    });
  }

  void clearCurrentChat() {
    _currentChatMessages = [];
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
