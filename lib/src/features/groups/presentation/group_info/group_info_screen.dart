import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GroupInfoScreen extends ConsumerWidget {
  const GroupInfoScreen({super.key, required this.groupId});

  /// Id группы из `/groups/:id/info`. Параметр наследует родитель `:id`.
  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(key: ValueKey(groupId));
  }
}
