import 'package:material_ui/material_ui.dart';
import 'package:flutter_echat/src/shared/widgets/t_navigation_sidebar.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Interactive', type: TNavigationSidebar)
Widget buildTNavigationSidebarInteractive(BuildContext context) {
  return _NavigationSidebarPreview(
    initialIndex: context.knobs.int.slider(
      label: 'currentIndex',
      initialValue: 0,
      min: 0,
      max: 3,
    ),
    chatsBadgeCount: context.knobs.int.slider(
      label: 'chatsBadgeCount',
      initialValue: 9,
      min: 0,
      max: 99,
    ),
    userName: context.knobs.string(
      label: 'userName',
      initialValue: 'MR. John Doe',
    ),
    userPhone: context.knobs.string(
      label: 'userPhone',
      initialValue: '+62 857-4852-1265',
    ),
  );
}

@widgetbook.UseCase(name: 'Чаты', type: TNavigationSidebar)
Widget buildTNavigationSidebarChats(BuildContext context) {
  return const _NavigationSidebarPreview(
    initialIndex: 0,
    chatsBadgeCount: 9,
  );
}

@widgetbook.UseCase(name: 'Группы', type: TNavigationSidebar)
Widget buildTNavigationSidebarGroups(BuildContext context) {
  return const _NavigationSidebarPreview(initialIndex: 1);
}

@widgetbook.UseCase(name: 'Профиль', type: TNavigationSidebar)
Widget buildTNavigationSidebarProfile(BuildContext context) {
  return const _NavigationSidebarPreview(initialIndex: 2);
}

@widgetbook.UseCase(name: 'Ещё', type: TNavigationSidebar)
Widget buildTNavigationSidebarMore(BuildContext context) {
  return const _NavigationSidebarPreview(initialIndex: 3);
}

/// Превью sidebar: вкладки, badge, Dark Mode и профиль через локальный State.
class _NavigationSidebarPreview extends StatefulWidget {
  const _NavigationSidebarPreview({
    required this.initialIndex,
    this.chatsBadgeCount = 0,
    this.userName = 'MR. John Doe',
    this.userPhone = '+62 857-4852-1265',
  });

  final int initialIndex;
  final int chatsBadgeCount;
  final String userName;
  final String userPhone;

  @override
  State<_NavigationSidebarPreview> createState() =>
      _NavigationSidebarPreviewState();
}

class _NavigationSidebarPreviewState extends State<_NavigationSidebarPreview> {
  late int _currentIndex = widget.initialIndex;
  late int _badgeCount = widget.chatsBadgeCount;
  bool _isDarkMode = false;

  @override
  void didUpdateWidget(covariant _NavigationSidebarPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      _currentIndex = widget.initialIndex;
    }
    if (oldWidget.chatsBadgeCount != widget.chatsBadgeCount) {
      _badgeCount = widget.chatsBadgeCount;
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = ['Чаты', 'Группы', 'Профиль', 'Ещё'];

    return Scaffold(
      body: Row(
        children: [
          TNavigationSidebar(
            currentIndex: _currentIndex,
            onDestinationSelected: (index) =>
                setState(() => _currentIndex = index),
            chatsBadgeCount: _badgeCount > 0 ? _badgeCount : null,
            isDarkMode: _isDarkMode,
            onDarkModeTap: () => setState(() => _isDarkMode = !_isDarkMode),
            userName: widget.userName,
            userPhone: widget.userPhone,
            onUserTap: () {},
          ),
          Expanded(
            child: Center(
              child: Text(
                '${labels[_currentIndex]}'
                '${_isDarkMode ? ' · dark' : ''}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
