import 'package:material_ui/material_ui.dart';
import 'package:flutter_echat/src/shared/widgets/t_avatar_widget.dart';
import 'package:flutter_echat/src/shared/widgets/t_icon_widget.dart';
import 'package:flutter_echat/src/shared/widgets/t_logo.dart';
import 'package:flutter_echat/src/utils/constants/sizes.dart';
import 'package:flutter_echat/src/utils/theme/widget_themes/navigation_chrome_theme.dart';

/// Расширенный боковой chrome (desktop): логотип · вкладки · Dark Mode · профиль.
///
/// Dumb-виджет (`shared/widgets`): только визуал и колбэки, без Riverpod,
/// Firebase и `go_router`. Хост (smart `nav_shell`) передаёт
/// [currentIndex] и обрабатывает [onDestinationSelected] (например `goBranch`).
///
/// Ширина — [TNavigationChromeTheme.sidebarWidth] (~240). Активная вкладка —
/// pill с [TNavigationChromeTheme.selectedGradient]; опциональный badge
/// unread на «Чаты» через [chatsBadgeCount].
/// Порядок пунктов совпадает с ветками `StatefulShellRoute` (0…3).
///
/// Пример (smart `nav_shell`, desktop):
/// ```dart
/// Row(
///   children: [
///     TNavigationSidebar(
///       currentIndex: navigationShell.currentIndex,
///       onDestinationSelected: (i) => navigationShell.goBranch(i),
///       chatsBadgeCount: 9,
///       isDarkMode: false,
///       onDarkModeTap: () {},
///       userName: 'MR. John Doe',
///       userPhone: '+62 857-4852-1265',
///     ),
///     Expanded(child: navigationShell),
///   ],
/// )
/// ```
class TNavigationSidebar extends StatelessWidget {
  const TNavigationSidebar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    this.chatsBadgeCount,
    this.isDarkMode = false,
    this.onDarkModeTap,
    this.userName,
    this.userPhone,
    this.onUserTap,
  });

  /// Индекс активной вкладки (`0`…`3`, тот же, что у ветки shell).
  final int currentIndex;

  /// Вызов при тапе по пункту; хост меняет ветку / маршрут.
  final ValueChanged<int> onDestinationSelected;

  /// Unread на «Чаты»; badge только если значение > 0.
  final int? chatsBadgeCount;

  /// Текущий тёмный режим (для семантики / будущего toggle UI).
  final bool isDarkMode;

  /// Тап по строке «Тёмный режим».
  final VoidCallback? onDarkModeTap;

  /// Имя в карточке профиля; без имени карточка не рисуется.
  final String? userName;

  /// Телефон под именем.
  final String? userPhone;

  /// Тап по карточке профиля.
  final VoidCallback? onUserTap;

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
    final pad = theme.sidebarHorizontalPadding;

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
            width: theme.sidebarWidth,
            child: Padding(
              padding: EdgeInsets.fromLTRB(pad, 16, pad, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TLogo(
                      variant: TLogoVariant.full,
                      height: theme.logoFullHeight,
                    ),
                  ),
                  gapH24,
                  for (var i = 0; i < _destinations.length; i++) ...[
                    if (i > 0) gapH8,
                    _TNavigationSidebarItem(
                      destination: _destinations[i],
                      selected: currentIndex == i,
                      badgeCount: i == 0 ? chatsBadgeCount : null,
                      onTap: () => onDestinationSelected(i),
                    ),
                  ],
                  const Spacer(),
                  if (onDarkModeTap != null)
                    _TDarkModeRow(
                      isDarkMode: isDarkMode,
                      onTap: onDarkModeTap!,
                    ),
                  if (name != null && name.isNotEmpty) ...[
                    gapH12,
                    Divider(height: 1, thickness: 1, color: theme.dividerColor),
                    gapH12,
                    _TSidebarUserCard(
                      name: name,
                      phone: userPhone,
                      onTap: onUserTap,
                    ),
                  ],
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

/// Пункт sidebar: иконка + лейбл; active — pill; опциональный badge.
class _TNavigationSidebarItem extends StatelessWidget {
  const _TNavigationSidebarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
    this.badgeCount,
  });

  final _NavDestination destination;
  final bool selected;
  final VoidCallback onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final theme = TNavigationChromeTheme.of(context);
    final color =
        selected ? theme.selectedForegroundColor : theme.inactiveColor;
    final showBadge = badgeCount != null && badgeCount! > 0;

    final content = Row(
      children: [
        gapW12,
        TIconWidget(
          icon: selected ? destination.selectedIcon : destination.icon,
          applyColorFilter: !selected,
          color: selected ? null : theme.inactiveColor,
        ),
        gapW12,
        Expanded(
          child: Text(
            destination.label,
            style: theme.labelStyle.copyWith(
              color: color,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (showBadge)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _TUnreadBadge(count: badgeCount!),
          )
        else
          gapW12,
      ],
    );

    return Semantics(
      button: true,
      selected: selected,
      label: showBadge
          ? '${destination.label}, $badgeCount'
          : destination.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(theme.sidebarItemBorderRadius),
        child: selected
            ? DecoratedBox(
                decoration: BoxDecoration(
                  gradient: theme.selectedGradient,
                  borderRadius:
                      BorderRadius.circular(theme.sidebarItemBorderRadius),
                ),
                child: SizedBox(
                  height: theme.sidebarItemHeight,
                  child: content,
                ),
              )
            : SizedBox(
                height: theme.sidebarItemHeight,
                child: content,
              ),
      ),
    );
  }
}

class _TUnreadBadge extends StatelessWidget {
  const _TUnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = TNavigationChromeTheme.of(context);
    final label = count > 99 ? '99+' : '$count';

    return Container(
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: theme.badgeBackgroundColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: theme.badgeTextStyle.copyWith(
          color: theme.badgeForegroundColor,
        ),
      ),
    );
  }
}

class _TDarkModeRow extends StatelessWidget {
  const _TDarkModeRow({
    required this.isDarkMode,
    required this.onTap,
  });

  final bool isDarkMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = TNavigationChromeTheme.of(context);

    return Semantics(
      button: true,
      label: 'Тёмный режим',
      toggled: isDarkMode,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(theme.sidebarItemBorderRadius),
        child: SizedBox(
          height: theme.sidebarItemHeight,
          child: Row(
            children: [
              gapW12,
              Icon(
                Icons.dark_mode_outlined,
                size: 24,
                color: theme.inactiveColor,
              ),
              gapW12,
              Text(
                'Тёмный режим',
                style: theme.darkModeLabelStyle.copyWith(
                  color: theme.inactiveColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TSidebarUserCard extends StatelessWidget {
  const _TSidebarUserCard({
    required this.name,
    this.phone,
    this.onTap,
  });

  final String name;
  final String? phone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = TNavigationChromeTheme.of(context);

    final child = Row(
      children: [
        TAvatarWidget(name: name, size: theme.avatarSize),
        gapW12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                style: theme.userNameStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (phone != null && phone!.isNotEmpty)
                Text(
                  phone!,
                  style: theme.userPhoneStyle.copyWith(
                    color: theme.inactiveColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );

    return Semantics(
      button: onTap != null,
      label: phone != null && phone!.isNotEmpty ? '$name, $phone' : name,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: child,
        ),
      ),
    );
  }
}
