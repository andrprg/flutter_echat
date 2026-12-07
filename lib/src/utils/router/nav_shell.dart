import 'package:flutter_echat/src/shared/widgets/t_bottom_nav_bar.dart';
import 'package:flutter_echat/src/shared/widgets/t_navigation_rail.dart';
import 'package:flutter_echat/src/shared/widgets/t_navigation_sidebar.dart';
import 'package:flutter_echat/src/utils/providers/app_breakpoint_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Smart-chrome уже вошедшего пользователя.
///
/// Создаётся только из `builder` у `StatefulShellRoute.indexedStack`.
/// Breakpoint читает [ResponsiveBuilder]; сам shell пути вкладок не знает
/// и экраны фич не импортирует.
class NavShell extends ConsumerWidget {
  const NavShell({super.key, required this.navigationShell});

  /// Тело активной ветки и контроллер вкладок (`currentIndex`, `goBranch`).
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = navigationShell.currentIndex;

    void onSelect(int i) {
      navigationShell.goBranch(
        i,
        // повторный тап по активной вкладке → сброс стека ветки к корню
        initialLocation: i == currentIndex,
      );
    }

    return ResponsiveBuilder(
      phone: (_) => Scaffold(
        body: navigationShell,
        bottomNavigationBar: TBottomNavBar(
          currentIndex: currentIndex,
          onDestinationSelected: onSelect,
        ),
      ),
      tablet: (_) => Scaffold(
        body: Row(
          children: [
            TNavigationRail(
              currentIndex: currentIndex,
              onDestinationSelected: onSelect,
            ),
            Expanded(child: navigationShell),
          ],
        ),
      ),
      desktop: (_) => Scaffold(
        body: Row(
          children: [
            TNavigationSidebar(
              currentIndex: currentIndex,
              onDestinationSelected: onSelect,
            ),
            Expanded(child: navigationShell),
          ],
        ),
      ),
    );
  }
}
