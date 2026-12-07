import 'package:flutter_echat/src/features/chats/presentation/chat_list/chat_list_screen.dart';
import 'package:flutter_echat/src/features/chats/presentation/chat_thread/chat_thread_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Smart-корень ветки чатов.
///
/// На `/chats` [selectedChatId] пустой — список. На `/chats/:id` id приходит
/// из дочернего маршрута и уходит в переписку. Широкая раскладка (`TwoPane`)
/// подключится вместе с layout, пока обе ширины показывают одну колонку.
class ChatsShellScreen extends ConsumerWidget {
  const ChatsShellScreen({super.key, this.selectedChatId});

  /// Id чата из `/chats/:id`. На корне ветки равен null.
  final String? selectedChatId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatId = selectedChatId;
    if (chatId == null) return const ChatListScreen();
    return ChatThreadScreen(chatId: chatId);
  }
}
