// dart format width=80
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering

// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AppGenerator
// **************************************************************************

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:flutter_echat_widgetbook/components/t_avatar.dart'
    as _flutter_echat_widgetbook_components_t_avatar;
import 'package:flutter_echat_widgetbook/components/t_bottom_nav_bar.dart'
    as _flutter_echat_widgetbook_components_t_bottom_nav_bar;
import 'package:flutter_echat_widgetbook/components/t_button.dart'
    as _flutter_echat_widgetbook_components_t_button;
import 'package:flutter_echat_widgetbook/components/t_error_banner.dart'
    as _flutter_echat_widgetbook_components_t_error_banner;
import 'package:flutter_echat_widgetbook/components/t_introduce_page_indicator.dart'
    as _flutter_echat_widgetbook_components_t_introduce_page_indicator;
import 'package:flutter_echat_widgetbook/components/t_logo.dart'
    as _flutter_echat_widgetbook_components_t_logo;
import 'package:flutter_echat_widgetbook/components/t_navigation_rail.dart'
    as _flutter_echat_widgetbook_components_t_navigation_rail;
import 'package:flutter_echat_widgetbook/components/t_navigation_sidebar.dart'
    as _flutter_echat_widgetbook_components_t_navigation_sidebar;
import 'package:widgetbook/widgetbook.dart' as _widgetbook;

final directories = <_widgetbook.WidgetbookNode>[
  _widgetbook.WidgetbookFolder(
    name: 'features',
    children: [
      _widgetbook.WidgetbookFolder(
        name: 'onboarding',
        children: [
          _widgetbook.WidgetbookFolder(
            name: 'presentation',
            children: [
              _widgetbook.WidgetbookFolder(
                name: 'introduce',
                children: [
                  _widgetbook.WidgetbookFolder(
                    name: 'widgets',
                    children: [
                      _widgetbook.WidgetbookComponent(
                        name: 'TIntroducePageIndicator',
                        useCases: [
                          _widgetbook.WidgetbookUseCase(
                            name: 'First',
                            builder:
                                _flutter_echat_widgetbook_components_t_introduce_page_indicator
                                    .buildTIntroducePageIndicatorFirst,
                          ),
                          _widgetbook.WidgetbookUseCase(
                            name: 'Interactive',
                            builder:
                                _flutter_echat_widgetbook_components_t_introduce_page_indicator
                                    .buildTIntroducePageIndicatorInteractive,
                          ),
                          _widgetbook.WidgetbookUseCase(
                            name: 'Last',
                            builder:
                                _flutter_echat_widgetbook_components_t_introduce_page_indicator
                                    .buildTIntroducePageIndicatorLast,
                          ),
                          _widgetbook.WidgetbookUseCase(
                            name: 'Middle',
                            builder:
                                _flutter_echat_widgetbook_components_t_introduce_page_indicator
                                    .buildTIntroducePageIndicatorMiddle,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  _widgetbook.WidgetbookFolder(
    name: 'shared',
    children: [
      _widgetbook.WidgetbookFolder(
        name: 'widgets',
        children: [
          _widgetbook.WidgetbookComponent(
            name: 'TAvatarWidget',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'Default',
                builder: _flutter_echat_widgetbook_components_t_avatar
                    .buildTAvatarDefault,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Interactive',
                builder: _flutter_echat_widgetbook_components_t_avatar
                    .buildTAvatarInteractive,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Online',
                builder: _flutter_echat_widgetbook_components_t_avatar
                    .buildTAvatarOnline,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'TBottomNavBar',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'Interactive',
                builder: _flutter_echat_widgetbook_components_t_bottom_nav_bar
                    .buildTBottomNavBarInteractive,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Группы',
                builder: _flutter_echat_widgetbook_components_t_bottom_nav_bar
                    .buildTBottomNavBarGroups,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Ещё',
                builder: _flutter_echat_widgetbook_components_t_bottom_nav_bar
                    .buildTBottomNavBarMore,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Профиль',
                builder: _flutter_echat_widgetbook_components_t_bottom_nav_bar
                    .buildTBottomNavBarProfile,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Чаты',
                builder: _flutter_echat_widgetbook_components_t_bottom_nav_bar
                    .buildTBottomNavBarChats,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'TButtonWidget',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'Danger',
                builder: _flutter_echat_widgetbook_components_t_button
                    .buildTButtonDanger,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Disabled',
                builder: _flutter_echat_widgetbook_components_t_button
                    .buildTButtonDisabled,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Interactive',
                builder: _flutter_echat_widgetbook_components_t_button
                    .buildTButtonInteractive,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Loading',
                builder: _flutter_echat_widgetbook_components_t_button
                    .buildTButtonLoading,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Primary',
                builder: _flutter_echat_widgetbook_components_t_button
                    .buildTButtonPrimary,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'TErrorBannerWidget',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'Auth',
                builder: _flutter_echat_widgetbook_components_t_error_banner
                    .buildTErrorBannerAuth,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Interactive',
                builder: _flutter_echat_widgetbook_components_t_error_banner
                    .buildTErrorBannerInteractive,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Long message',
                builder: _flutter_echat_widgetbook_components_t_error_banner
                    .buildTErrorBannerLongMessage,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Network',
                builder: _flutter_echat_widgetbook_components_t_error_banner
                    .buildTErrorBannerNetwork,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Unexpected',
                builder: _flutter_echat_widgetbook_components_t_error_banner
                    .buildTErrorBannerUnexpected,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'TLogo',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'Full',
                builder:
                    _flutter_echat_widgetbook_components_t_logo.buildTLogoFull,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Mark',
                builder:
                    _flutter_echat_widgetbook_components_t_logo.buildTLogoMark,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'TNavigationRail',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'Interactive',
                builder: _flutter_echat_widgetbook_components_t_navigation_rail
                    .buildTNavigationRailInteractive,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Без аватара',
                builder: _flutter_echat_widgetbook_components_t_navigation_rail
                    .buildTNavigationRailNoAvatar,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Группы',
                builder: _flutter_echat_widgetbook_components_t_navigation_rail
                    .buildTNavigationRailGroups,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Ещё',
                builder: _flutter_echat_widgetbook_components_t_navigation_rail
                    .buildTNavigationRailMore,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Профиль',
                builder: _flutter_echat_widgetbook_components_t_navigation_rail
                    .buildTNavigationRailProfile,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Чаты',
                builder: _flutter_echat_widgetbook_components_t_navigation_rail
                    .buildTNavigationRailChats,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'TNavigationSidebar',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'Interactive',
                builder:
                    _flutter_echat_widgetbook_components_t_navigation_sidebar
                        .buildTNavigationSidebarInteractive,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Группы',
                builder:
                    _flutter_echat_widgetbook_components_t_navigation_sidebar
                        .buildTNavigationSidebarGroups,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Ещё',
                builder:
                    _flutter_echat_widgetbook_components_t_navigation_sidebar
                        .buildTNavigationSidebarMore,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Профиль',
                builder:
                    _flutter_echat_widgetbook_components_t_navigation_sidebar
                        .buildTNavigationSidebarProfile,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'Чаты',
                builder:
                    _flutter_echat_widgetbook_components_t_navigation_sidebar
                        .buildTNavigationSidebarChats,
              ),
            ],
          ),
        ],
      ),
    ],
  ),
];
