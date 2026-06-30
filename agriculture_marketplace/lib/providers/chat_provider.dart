import 'dart:async';
import 'package:flutter/material.dart';
import '../services/chat_service.dart';
import '../services/supabase_service.dart';
import '../models/chat_message.dart';

/// Chat provider with polling for real-time-like experience
/// (Supabase Realtime not available, using polling instead)
class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();

  // Conversations
  List<Map<String, dynamic>> _conversations = [];
  bool _conversationsLoading = false;

  // Messages for current conversation
  List<ChatMessage> _messages = [];
  String? _currentConversationId;
  String? _currentOtherUserId;
  bool _messagesLoading = false;

  // Polling timer
  Timer? _pollTimer;
  static const _pollInterval = Duration(seconds: 5);

  // Getters
  List<Map<String, dynamic>> get conversations => _conversations;
  bool get conversationsLoading => _conversationsLoading;
  List<ChatMessage> get messages => _messages;
  bool get messagesLoading => _messagesLoading;
  String? get currentConversationId => _currentConversationId;

  ChatProvider() {
    if (SupabaseService.isInitialized) {
      loadConversations();
    }
  }

  /// Load all conversations for current user
  Future<void> loadConversations() async {
    if (!SupabaseService.isInitialized) return;

    _conversationsLoading = true;
    notifyListeners();

    try {
      _conversations = await _chatService.getConversations();
    } catch (e) {
      debugPrint('Error loading conversations: $e');
      _conversations = [];
    }

    _conversationsLoading = false;
    notifyListeners();
  }

  /// Start polling messages for a conversation
  void startConversation(String conversationId, {String? otherUserId}) {
    _currentConversationId = conversationId;
    _currentOtherUserId = otherUserId;
    _messages = [];

    // Stop any existing polling
    stopPolling();

    // Load messages immediately
    _fetchMessages();

    // Start polling
    _pollTimer = Timer.periodic(_pollInterval, (_) => _fetchMessages());
  }

  /// Start or get conversation with a specific user
  Future<String?> getOrCreateConversation(String otherUserId) async {
    if (!SupabaseService.isInitialized) return null;

    try {
      // Send an empty initial message to create conversation
      // or use existing getOrCreateConversation logic
      final currentUserId = SupabaseService.currentUser?.id;
      if (currentUserId == null) return null;

      // Check for existing conversation
      for (final conv in _conversations) {
        final user1 = conv['user1_id']?.toString();
        final user2 = conv['user2_id']?.toString();
        if ((user1 == currentUserId && user2 == otherUserId) ||
            (user1 == otherUserId && user2 == currentUserId)) {
          return conv['id']?.toString();
        }
      }

      // Create new by sending first message (or we could expose _getOrCreateConversation)
      // For now, we'll let the chat screen handle this when first message is sent
      return null;
    } catch (e) {
      debugPrint('Error getting/creating conversation: $e');
      return null;
    }
  }

  /// Fetch messages for current conversation
  Future<void> _fetchMessages() async {
    if (_currentConversationId == null) return;

    try {
      final messages = await _chatService.getMessages(_currentConversationId!);
      _messages = messages;
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching messages: $e');
    }
  }

  /// Send a message
  Future<bool> sendMessage(String content) async {
    if (content.trim().isEmpty) return false;
    if (_currentOtherUserId == null && _currentConversationId == null)
      return false;

    _messagesLoading = true;
    notifyListeners();

    try {
      // If we have otherUserId, send message (this will create conversation if needed)
      if (_currentOtherUserId != null) {
        final message = await _chatService.sendMessage(
          receiverId: _currentOtherUserId!,
          content: content.trim(),
        );

        // Update conversation ID if this was first message
        if (_currentConversationId == null) {
          _currentConversationId = message.conversationId;
        }

        // Add message to local list immediately
        _messages.add(message);
      }

      _messagesLoading = false;
      notifyListeners();

      // Refresh conversations list
      loadConversations();

      return true;
    } catch (e) {
      debugPrint('Error sending message: $e');
      _messagesLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Stop polling
  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  /// Clear current conversation
  void clearCurrentConversation() {
    stopPolling();
    _currentConversationId = null;
    _currentOtherUserId = null;
    _messages = [];
    notifyListeners();
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }
}
