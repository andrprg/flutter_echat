import 'package:material_ui/material_ui.dart';
import 'package:flutter_echat/src/shared/widgets/t_avatar_widget.dart';
import 'package:flutter_echat/src/shared/widgets/t_icon_widget.dart';
import 'package:flutter_echat/src/shared/widgets/t_logo.dart';
import 'package:flutter_echat/src/utils/constants/sizes.dart';
import 'package:flutter_echat/src/utils/theme/widget_themes/navigation_chrome_theme.dart';

/// Сжатый боковой chrome (tablet): логотип-знак · 4 вкладки · аватар.
///
/// Dumb-виджет (`shared/widgets`): только визуал и колбэки, без Riverpod,
/// Firebase и `go_router`. Хост (smart `nav_shell`) передаёт
/// [currentIndex] и обрабатывает [onDestinationSelected] (например `goBranch`).
///
/// Ширина — [TNavigationChromeTheme.railWidth] (~72). Активная вкладка —
/// квадратная плитка с [TNavigationChromeTheme.selectedGradient].
/// Порядок пунктов совпадает с ветками `StatefulShellRoute` (0…3).
///
/// Пример (smart `nav_shell`, tablet):
/// ```dart
/// Row(
///   children: [
///     TNavigationRail(
///       currentIndex: navigationShell.currentIndex,
///       onDestinationSelected: (i) => navigationShell.goBranch(i),
///       userName: 'John Doe',
///     ),
///     Expanded(child: navigationShell),
///   ],
/// )
/// ```
class TNavigationRail extends StatelessWidget {
  const TNavigationRail({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    this.userName,
    this.onAvatarTap,
  });

  /// Индекс активной вкладки (`0`…`3`, тот же, что у ветки shell).
  final int currentIndex;

  /// Вызов при тапе по пункту; хост меняет ветку / маршрут.
  final ValueChanged<int> onDestinationSelected;

  /// Имя для аватара снизу; если null — аватар не рисуется.
  final String? userName;

  /// Тап по аватару (опционально).
  final VoidCallback? onAvatarTap;

  static const List<_NavDestination> _destinations = [
    _NavDestination(
      label: 'Чаты',
      icon: 'chat',
      selectedIcon: 'chat_selected',
    ),
    _NavDestination(
      label: 'Группы',
      icon: 'groups',
      selectedIcon: 'groups_selected',
    ),
    _NavDestination(
      label: 'Профиль',
      icon: 'profile',
      selectedIcon: 'profile_selected',
    ),
    _NavDestination(
      label: 'Ещё',
      icon: 'more',
      selectedIcon: 'more_selected',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    assert(
      currentIndex >= 0 && currentIndex < _destinations.length,
      'currentIndex ($currentIndex) вне диапазона 0..${_destinations.length - 1}',
    );

    final theme = TNavigationChromeTheme.of(context);
    final name = userName;

    return Material(
      color: theme.backgroundColor,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.backgroundColor,
          border: Border(
            right: BorderSide(color: theme.borderColor),
          ),
        ),
        child: SafeArea(
          right: false,
          child: SizedBox(
            width: theme.railWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  TLogo(
                    variant: TLogoVariant.mark,
                    width: theme.logoMarkSize,
                    height: theme.logoMarkSize,
                  ),
                  gapH24,
                  for (var i = 0; i < _destinations.length; i++) ...[
                    if (i > 0) gapH8,
                    _TNavigationRailItem(
                      destination: _destinations[i],
                      selected: currentIndex == i,
                      onTap: () => onDestinationSelected(i),
                    ),
                  ],
                  const Spacer(),
                  if (name != null && name.isNotEmpty)
                    Semantics(
                      button: onAvatarTap != null,
                      label: name,
                      child: InkWell(
                        onTap: onAvatarTap,
                        customBorder: const CircleBorder(),
                        child: TAvatarWidget(
                          name: name,
                          size: theme.avatarSize,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final String icon;
  final String selectedIcon;
}

/// Пункт rail: inactive — outline-иконка; active — плитка с градиентом.
class _TNavigationRailItem extends StatelessWidget {
  const _TNavigationRailItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = TNavigationChromeTheme.of(context);

    final icon = TIconWidget(
      icon: selected ? destination.selectedIcon : destination.icon,
      applyColorFilter: !selected,
      color: selected ? null : theme.inactiveColor,
    );

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(theme.railTileBorderRadius),
        child: Center(
          child: selected
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: theme.selectedGradient,
                    borderRadius:
                        BorderRadius.circular(theme.railTileBorderRadius),
                  ),
                  child: SizedBox(
                    width: theme.railTileSize,
                    height: theme.railTileSize,
                    child: Center(child: icon),
                  ),
                )
              : SizedBox(
                  width: theme.railTileSize,
                  height: theme.railTileSize,
                  child: Center(child: icon),
                ),
        ),
      ),
    );
  }
}
