import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import '../models/chat_message.dart';

/// Chat service for messaging between users
class ChatService {
  final _supabase = SupabaseService.client;

  /// Get all conversations for current user
  Future<List<Map<String, dynamic>>> getConversations() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      // Get conversations where user is sender or receiver
      final conversations = await _supabase
          .from('conversations')
          .select('*, participants(*), last_message(*)')
          .or('user1_id.eq.${user.id},user2_id.eq.${user.id}')
          .order('updated_at', ascending: false);

      return List<Map<String, dynamic>>.from(conversations);
    } catch (e) {
      // If conversations table doesn't exist, return empty list
      return [];
    }
  }

  /// Get messages for a conversation
  Future<List<ChatMessage>> getMessages(String conversationId) async {
    try {
      final messages = await _supabase
          .from('messages')
          .select()
          .eq('conversation_id', conversationId)
          .order('created_at', ascending: true);

      return (messages as List)
          .map((json) => ChatMessage.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Send a message
  Future<ChatMessage> sendMessage({
    required String receiverId,
    required String content,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Get or create conversation
      String conversationId = await _getOrCreateConversation(receiverId);

      // Insert message
      final message = await _supabase
          .from('messages')
          .insert({
            'conversation_id': conversationId,
            'sender_id': user.id,
            'receiver_id': receiverId,
            'content': content,
          })
          .select()
          .single();

      // Update conversation updated_at
      await _supabase
          .from('conversations')
          .update({'updated_at': DateTime.now().toIso8601String()})
          .eq('id', conversationId);

      return ChatMessage.fromJson(message);
    } catch (e) {
      throw Exception('Failed to send message: ${e.toString()}');
    }
  }

  /// Get or create a conversation between two users
  Future<String> _getOrCreateConversation(String otherUserId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Try to find existing conversation
      final existing = await _supabase
          .from('conversations')
          .select('id')
          .or(
            'and(user1_id.eq.${user.id},user2_id.eq.$otherUserId),and(user1_id.eq.$otherUserId,user2_id.eq.${user.id})',
          )
          .maybeSingle();

      if (existing != null) {
        return existing['id'] as String;
      }

      // Create new conversation
      final conversation = await _supabase
          .from('conversations')
          .insert({'user1_id': user.id, 'user2_id': otherUserId})
          .select('id')
          .single();

      return conversation['id'] as String;
    } catch (e) {
      throw Exception('Failed to get or create conversation: ${e.toString()}');
    }
  }

  /// Subscribe to new messages in a conversation
  RealtimeChannel subscribeToMessages(
    String conversationId,
    void Function(ChatMessage message) onNewMessage,
  ) {
    final channel = _supabase.channel('messages:$conversationId');
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'messages',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'conversation_id',
        value: conversationId,
      ),
      callback: (payload) {
        try {
          final newRecord = payload.newRecord;
          if (newRecord.isNotEmpty) {
            final message = ChatMessage.fromJson(newRecord);
            onNewMessage(message);
          }
        } catch (e) {
          // Ignore errors in realtime callback
        }
      },
    );
    channel.subscribe();

    return channel;
  }

  /// Unsubscribe from messages
  Future<void> unsubscribeFromMessages(RealtimeChannel channel) async {
    await _supabase.removeChannel(channel);
  }
}
