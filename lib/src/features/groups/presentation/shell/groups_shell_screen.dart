import 'package:flutter_echat/src/features/groups/presentation/group_list/group_list_screen.dart';
import 'package:flutter_echat/src/features/groups/presentation/group_thread/group_thread_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Smart-корень ветки групп.
///
/// На `/groups` [selectedGroupId] пустой — список. На `/groups/:id` id приходит
/// из дочернего маршрута. `/groups/create` и `/groups/:id/info` — отдельные
/// страницы стека ветки, не этот shell.
class GroupsShellScreen extends ConsumerWidget {
  const GroupsShellScreen({super.key, this.selectedGroupId});

  /// Id группы из `/groups/:id`. На корне ветки равен null.
  final String? selectedGroupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupId = selectedGroupId;
    if (groupId == null) return const GroupListScreen();
    return GroupThreadScreen(groupId: groupId);
  }
}
