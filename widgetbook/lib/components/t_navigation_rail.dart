import 'package:material_ui/material_ui.dart';
import 'package:flutter_echat/src/shared/widgets/t_navigation_rail.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Interactive', type: TNavigationRail)
Widget buildTNavigationRailInteractive(BuildContext context) {
  return _NavigationRailPreview(
    initialIndex: context.knobs.int.slider(
      label: 'currentIndex',
      initialValue: 0,
      min: 0,
      max: 3,
    ),
    userName: context.knobs.string(
      label: 'userName',
      initialValue: 'John Doe',
    ),
  );
}

@widgetbook.UseCase(name: 'Чаты', type: TNavigationRail)
Widget buildTNavigationRailChats(BuildContext context) {
  return const _NavigationRailPreview(
    initialIndex: 0,
    userName: 'John Doe',
  );
}

@widgetbook.UseCase(name: 'Группы', type: TNavigationRail)
Widget buildTNavigationRailGroups(BuildContext context) {
  return const _NavigationRailPreview(
    initialIndex: 1,
    userName: 'John Doe',
  );
}

@widgetbook.UseCase(name: 'Профиль', type: TNavigationRail)
Widget buildTNavigationRailProfile(BuildContext context) {
  return const _NavigationRailPreview(
    initialIndex: 2,
    userName: 'John Doe',
  );
}

@widgetbook.UseCase(name: 'Ещё', type: TNavigationRail)
Widget buildTNavigationRailMore(BuildContext context) {
  return const _NavigationRailPreview(
    initialIndex: 3,
    userName: 'John Doe',
  );
}

@widgetbook.UseCase(name: 'Без аватара', type: TNavigationRail)
Widget buildTNavigationRailNoAvatar(BuildContext context) {
  return const _NavigationRailPreview(initialIndex: 0);
}

/// Превью сжатого rail: выбор вкладки через локальный State.
class _NavigationRailPreview extends StatefulWidget {
  const _NavigationRailPreview({
    required this.initialIndex,
    this.userName,
  });

  final int initialIndex;
  final String? userName;

  @override
  State<_NavigationRailPreview> createState() => _NavigationRailPreviewState();
}

class _NavigationRailPreviewState extends State<_NavigationRailPreview> {
  late int _currentIndex = widget.initialIndex;

  @override
  void didUpdateWidget(covariant _NavigationRailPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      _currentIndex = widget.initialIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = ['Чаты', 'Группы', 'Профиль', 'Ещё'];
    final name = widget.userName;
    final hasName = name != null && name.isNotEmpty;

    return Scaffold(
      body: Row(
        children: [
          TNavigationRail(
            currentIndex: _currentIndex,
            onDestinationSelected: (index) =>
                setState(() => _currentIndex = index),
            userName: hasName ? name : null,
          ),
          Expanded(
            child: Center(
              child: Text(
                labels[_currentIndex],
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
