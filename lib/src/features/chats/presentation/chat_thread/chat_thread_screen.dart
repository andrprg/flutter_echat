import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChatThreadScreen extends ConsumerWidget {
  const ChatThreadScreen({super.key, required this.chatId});

  /// Id чата из `/chats/:id`.
  final String chatId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(key: ValueKey(chatId));
  }
}