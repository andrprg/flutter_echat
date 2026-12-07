import 'package:flutter/material.dart' as flutter;
import 'package:flutter_echat/src/shared/widgets/t_error_banner_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as mui;

void main() {
  testWidgets(
    'баннер строится под MaterialApp из package:flutter',
    (tester) async {
      await tester.pumpWidget(
        flutter.MaterialApp(
          home: TErrorBannerWidget(
            message: 'Нет сети',
            onClose: () {},
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Нет сети'), findsOneWidget);
      expect(
        tester.widget<mui.IconButton>(find.byType(mui.IconButton)).tooltip,
        'Закрыть',
      );
    },
  );

  testWidgets('баннер берёт tooltip из локализаций material_ui', (tester) async {
    await tester.pumpWidget(
      const mui.MaterialApp(
        home: TErrorBannerWidget(
          message: 'Нет сети',
          onClose: _noop,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<mui.IconButton>(find.byType(mui.IconButton)).tooltip,
      'Close',
    );
  });
}

void _noop() {}
