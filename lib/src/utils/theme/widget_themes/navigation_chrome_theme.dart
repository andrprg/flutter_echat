import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../../constants/colors.dart';
import '../../constants/sizes.dart';

/// Тема бокового chrome: [TNavigationRail] и [TNavigationSidebar].
///
/// Подключается через [ThemeData.extensions]; виджеты читают токены
/// через [TNavigationChromeTheme.of]. Не путать с [TBottomNavigatorBarTheme]
/// (отдельная тема phone bottom bar).
@immutable
class TNavigationChromeTheme
    extends ThemeExtension<TNavigationChromeTheme> {
  const TNavigationChromeTheme({
    required this.backgroundColor,
    required this.inactiveColor,
    required this.selectedForegroundColor,
    required this.selectedGradient,
    required this.dividerColor,
    required this.borderColor,
    required this.railWidth,
    required this.sidebarWidth,
    required this.railTileSize,
    required this.railTileBorderRadius,
    required this.sidebarItemHeight,
    required this.sidebarItemBorderRadius,
    required this.sidebarHorizontalPadding,
    required this.labelStyle,
    required this.userNameStyle,
    required this.userPhoneStyle,
    required this.darkModeLabelStyle,
    required this.badgeBackgroundColor,
    required this.badgeForegroundColor,
    required this.badgeTextStyle,
    required this.logoMarkSize,
    required this.logoFullHeight,
    required this.avatarSize,
  });

  /// Фон rail / sidebar.
  final Color backgroundColor;

  /// Цвет неактивных иконок и лейблов.
  final Color inactiveColor;

  /// Цвет иконки / лейбла на активной плитке.
  final Color selectedForegroundColor;

  /// Градиент активной плитки.
  final Gradient selectedGradient;

  /// Разделитель над карточкой профиля (sidebar).
  final Color dividerColor;

  /// Вертикальная граница справа от chrome.
  final Color borderColor;

  /// Ширина сжатого rail.
  final double railWidth;

  /// Ширина расширенного sidebar.
  final double sidebarWidth;

  /// Сторона квадратной selected-плитки в rail.
  final double railTileSize;

  /// Радиус selected-плитки в rail.
  final double railTileBorderRadius;

  /// Высота пункта sidebar (в т.ч. active pill).
  final double sidebarItemHeight;

  /// Радиус active pill в sidebar.
  final double sidebarItemBorderRadius;

  /// Горизонтальные отступы контента sidebar.
  final double sidebarHorizontalPadding;

  /// Стиль лейбла вкладки (цвет задаёт виджет).
  final TextStyle labelStyle;

  /// Имя пользователя в футере sidebar.
  final TextStyle userNameStyle;

  /// Телефон в футере sidebar.
  final TextStyle userPhoneStyle;

  /// Лейбл «Тёмный режим».
  final TextStyle darkModeLabelStyle;

  /// Фон бейджа unread.
  final Color badgeBackgroundColor;

  /// Цвет текста бейджа.
  final Color badgeForegroundColor;

  /// Стиль цифры в бейдже.
  final TextStyle badgeTextStyle;

  /// Размер знака логотипа в rail.
  final double logoMarkSize;

  /// Высота полного логотипа в sidebar.
  final double logoFullHeight;

  /// Диаметр аватара внизу chrome.
  final double avatarSize;

  static const TextStyle _labelStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
  );

  static const TextStyle _userNameStyleLight = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
    color: TColors.neutral900,
  );

  static const TextStyle _userNameStyleDark = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
    color: TColors.white,
  );

  static const TextStyle _userPhoneStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
  );

  static const TextStyle _darkModeLabelStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
  );

  static const TextStyle _badgeTextStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1,
  );

  /// Светлая тема side chrome.
  static const TNavigationChromeTheme light = TNavigationChromeTheme(
    backgroundColor: TColors.white,
    inactiveColor: TColors.neutral300,
    selectedForegroundColor: TColors.white,
    selectedGradient: TColors.gradientLightBlue,
    dividerColor: TColors.divider,
    borderColor: TColors.neutral50,
    railWidth: TSizes.railWidth,
    sidebarWidth: TSizes.sidebarWidth,
    railTileSize: 48,
    railTileBorderRadius: 12,
    sidebarItemHeight: 48,
    sidebarItemBorderRadius: 24,
    sidebarHorizontalPadding: 16,
    labelStyle: _labelStyle,
    userNameStyle: _userNameStyleLight,
    userPhoneStyle: _userPhoneStyle,
    darkModeLabelStyle: _darkModeLabelStyle,
    badgeBackgroundColor: TColors.white,
    badgeForegroundColor: TColors.blue500,
    badgeTextStyle: _badgeTextStyle,
    logoMarkSize: 40,
    logoFullHeight: 36,
    avatarSize: 40,
  );

  /// Тёмная тема side chrome.
  static const TNavigationChromeTheme dark = TNavigationChromeTheme(
    backgroundColor: TColors.neutral800,
    inactiveColor: TColors.neutral300,
    selectedForegroundColor: TColors.white,
    selectedGradient: TColors.gradientLightBlue,
    dividerColor: TColors.neutral700,
    borderColor: TColors.neutral700,
    railWidth: TSizes.railWidth,
    sidebarWidth: TSizes.sidebarWidth,
    railTileSize: 48,
    railTileBorderRadius: 12,
    sidebarItemHeight: 48,
    sidebarItemBorderRadius: 24,
    sidebarHorizontalPadding: 16,
    labelStyle: _labelStyle,
    userNameStyle: _userNameStyleDark,
    userPhoneStyle: _userPhoneStyle,
    darkModeLabelStyle: _darkModeLabelStyle,
    badgeBackgroundColor: TColors.white,
    badgeForegroundColor: TColors.blue500,
    badgeTextStyle: _badgeTextStyle,
    logoMarkSize: 40,
    logoFullHeight: 36,
    avatarSize: 40,
  );

  /// Токены side chrome из текущего [Theme].
  static TNavigationChromeTheme of(BuildContext context) {
    final theme = Theme.of(context).extension<TNavigationChromeTheme>();
    assert(
      theme != null,
      'TNavigationChromeTheme не зарегистрирован в ThemeData.extensions '
      '(см. TAppTheme).',
    );
    return theme!;
  }

  @override
  TNavigationChromeTheme copyWith({
    Color? backgroundColor,
    Color? inactiveColor,
    Color? selectedForegroundColor,
    Gradient? selectedGradient,
    Color? dividerColor,
    Color? borderColor,
    double? railWidth,
    double? sidebarWidth,
    double? railTileSize,
    double? railTileBorderRadius,
    double? sidebarItemHeight,
    double? sidebarItemBorderRadius,
    double? sidebarHorizontalPadding,
    TextStyle? labelStyle,
    TextStyle? userNameStyle,
    TextStyle? userPhoneStyle,
    TextStyle? darkModeLabelStyle,
    Color? badgeBackgroundColor,
    Color? badgeForegroundColor,
    TextStyle? badgeTextStyle,
    double? logoMarkSize,
    double? logoFullHeight,
    double? avatarSize,
  }) {
    return TNavigationChromeTheme(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      inactiveColor: inactiveColor ?? this.inactiveColor,
      selectedForegroundColor:
          selectedForegroundColor ?? this.selectedForegroundColor,
      selectedGradient: selectedGradient ?? this.selectedGradient,
      dividerColor: dividerColor ?? this.dividerColor,
      borderColor: borderColor ?? this.borderColor,
      railWidth: railWidth ?? this.railWidth,
      sidebarWidth: sidebarWidth ?? this.sidebarWidth,
      railTileSize: railTileSize ?? this.railTileSize,
      railTileBorderRadius:
          railTileBorderRadius ?? this.railTileBorderRadius,
      sidebarItemHeight: sidebarItemHeight ?? this.sidebarItemHeight,
      sidebarItemBorderRadius:
          sidebarItemBorderRadius ?? this.sidebarItemBorderRadius,
      sidebarHorizontalPadding:
          sidebarHorizontalPadding ?? this.sidebarHorizontalPadding,
      labelStyle: labelStyle ?? this.labelStyle,
      userNameStyle: userNameStyle ?? this.userNameStyle,
      userPhoneStyle: userPhoneStyle ?? this.userPhoneStyle,
      darkModeLabelStyle: darkModeLabelStyle ?? this.darkModeLabelStyle,
      badgeBackgroundColor:
          badgeBackgroundColor ?? this.badgeBackgroundColor,
      badgeForegroundColor:
          badgeForegroundColor ?? this.badgeForegroundColor,
      badgeTextStyle: badgeTextStyle ?? this.badgeTextStyle,
      logoMarkSize: logoMarkSize ?? this.logoMarkSize,
      logoFullHeight: logoFullHeight ?? this.logoFullHeight,
      avatarSize: avatarSize ?? this.avatarSize,
    );
  }

  @override
  TNavigationChromeTheme lerp(
    ThemeExtension<TNavigationChromeTheme>? other,
    double t,
  ) {
    if (other is! TNavigationChromeTheme) return this;
    return TNavigationChromeTheme(
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t)!,
      inactiveColor: Color.lerp(inactiveColor, other.inactiveColor, t)!,
      selectedForegroundColor: Color.lerp(
        selectedForegroundColor,
        other.selectedForegroundColor,
        t,
      )!,
      selectedGradient:
          Gradient.lerp(selectedGradient, other.selectedGradient, t)!,
      dividerColor: Color.lerp(dividerColor, other.dividerColor, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      railWidth: lerpDouble(railWidth, other.railWidth, t)!,
      sidebarWidth: lerpDouble(sidebarWidth, other.sidebarWidth, t)!,
      railTileSize: lerpDouble(railTileSize, other.railTileSize, t)!,
      railTileBorderRadius:
          lerpDouble(railTileBorderRadius, other.railTileBorderRadius, t)!,
      sidebarItemHeight:
          lerpDouble(sidebarItemHeight, other.sidebarItemHeight, t)!,
      sidebarItemBorderRadius: lerpDouble(
        sidebarItemBorderRadius,
        other.sidebarItemBorderRadius,
        t,
      )!,
      sidebarHorizontalPadding: lerpDouble(
        sidebarHorizontalPadding,
        other.sidebarHorizontalPadding,
        t,
      )!,
      labelStyle: TextStyle.lerp(labelStyle, other.labelStyle, t)!,
      userNameStyle: TextStyle.lerp(userNameStyle, other.userNameStyle, t)!,
      userPhoneStyle:
          TextStyle.lerp(userPhoneStyle, other.userPhoneStyle, t)!,
      darkModeLabelStyle:
          TextStyle.lerp(darkModeLabelStyle, other.darkModeLabelStyle, t)!,
      badgeBackgroundColor:
          Color.lerp(badgeBackgroundColor, other.badgeBackgroundColor, t)!,
      badgeForegroundColor:
          Color.lerp(badgeForegroundColor, other.badgeForegroundColor, t)!,
      badgeTextStyle:
          TextStyle.lerp(badgeTextStyle, other.badgeTextStyle, t)!,
      logoMarkSize: lerpDouble(logoMarkSize, other.logoMarkSize, t)!,
      logoFullHeight: lerpDouble(logoFullHeight, other.logoFullHeight, t)!,
      avatarSize: lerpDouble(avatarSize, other.avatarSize, t)!,
    );
  }
}
