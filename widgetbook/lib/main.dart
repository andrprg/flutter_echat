import 'package:flutter_echat/src/utils/theme/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

import 'main.directories.g.dart';

void main() {
  runApp(
    const ProviderScope(
      child: WidgetbookApp(),
    ),
  );
}

/// Entry point песочницы Widgetbook для dumb-виджетов E-Chat.
@widgetbook.App()
class WidgetbookApp extends StatelessWidget {
  const WidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      directories: directories,
      addons: [
        // ThemeAddon, а не MaterialThemeAddon: Widgetbook ещё на
        // package:flutter/material.dart, а темы E-Chat — material_ui.ThemeData.
        ThemeAddon<ThemeData>(
          themes: [
            WidgetbookTheme(name: 'Light', data: TAppTheme.lightTheme),
            WidgetbookTheme(name: 'Dark', data: TAppTheme.darkTheme),
          ],
          themeBuilder: (context, theme, child) {
            // Widgetbook.material — MaterialApp из package:flutter.
            // Виджеты E-Chat ищут MaterialLocalizations пакета material_ui.
            // Default* грузится синхронно и только для en.
            return Localizations(
              locale: const Locale('en'),
              delegates: const [
                DefaultMaterialLocalizations.delegate,
                DefaultWidgetsLocalizations.delegate,
              ],
              child: Theme(
                data: theme,
                child: ColoredBox(
                  color: theme.scaffoldBackgroundColor,
                  child: DefaultTextStyle(
                    style: theme.textTheme.bodyMedium!,
                    child: child,
                  ),
                ),
              ),
            );
          },
        ),
        ViewportAddon([
          Viewports.none,
          IosViewports.iPhoneSE,
          IosViewports.iPhone13,
          AndroidViewports.samsungGalaxyS20,
          AndroidViewports.samsungGalaxyNote20,
        ]),
        AlignmentAddon(),
        InspectorAddon(),
      ],
    );
  }
}
