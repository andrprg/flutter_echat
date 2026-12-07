import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GroupThreadScreen extends ConsumerWidget {
  const GroupThreadScreen({super.key, required this.groupId});

  /// Id группы из `/groups/:id`.
  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(key: ValueKey(groupId));
  }
}
