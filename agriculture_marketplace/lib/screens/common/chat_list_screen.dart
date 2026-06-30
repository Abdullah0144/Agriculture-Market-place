import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/chat_provider.dart';
import '../../services/supabase_service.dart';
import '../../theme/theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/top_appbar.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ChatProvider>().loadConversations();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final conversations = chatProvider.conversations;
    final currentUserId = SupabaseService.currentUser?.id;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const TopAppBar(title: 'Messages'),
      body: chatProvider.conversationsLoading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : conversations.isEmpty
          ? const EmptyState(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'No conversations yet',
              subtitle: 'Start chatting with farmers or customers',
            )
          : RefreshIndicator(
              onRefresh: chatProvider.loadConversations,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                itemCount: conversations.length,
                itemBuilder: (context, i) {
                  final conv = conversations[i];
                  final convId = conv['id']?.toString() ?? '';

                  // Determine the other user in conversation
                  final user1Id = conv['user1_id']?.toString();
                  final user2Id = conv['user2_id']?.toString();
                  final otherUserId = user1Id == currentUserId
                      ? user2Id
                      : user1Id;

                  // Get other user's name (from profile if available)
                  String otherUserName = 'User';
                  if (conv['user1_id_profile'] != null &&
                      user1Id != currentUserId) {
                    otherUserName = conv['user1_id_profile']['name'] ?? 'User';
                  } else if (conv['user2_id_profile'] != null &&
                      user2Id != currentUserId) {
                    otherUserName = conv['user2_id_profile']['name'] ?? 'User';
                  }

                  // Last message preview
                  final lastMessage = conv['last_message'];
                  String lastText = 'No messages yet';
                  if (lastMessage != null && lastMessage is Map) {
                    lastText =
                        lastMessage['content']?.toString() ?? 'No messages yet';
                  }

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.xs,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      side: BorderSide(
                        color: theme.colorScheme.outline.withValues(alpha: 0.2),
                      ),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer
                            .withValues(alpha: 0.3),
                        child: Text(
                          otherUserName.isNotEmpty
                              ? otherUserName[0].toUpperCase()
                              : 'U',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        otherUserName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        lastText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              conversationId: convId,
                              otherUserId: otherUserId ?? '',
                              title: otherUserName,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
    );
  }
}
