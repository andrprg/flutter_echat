import 'package:flutter_echat/src/shared/widgets/t_button_widget.dart';
import 'package:flutter_echat/src/shared/widgets/t_error_view.dart';
import 'package:flutter_echat/src/utils/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: TAppTheme.lightTheme,
      home: Scaffold(body: child),
    );
  }

  testWidgets('показывает текст ошибки и кнопку повтора', (tester) async {
    await tester.pumpWidget(
      wrap(
        TErrorView(
          message: 'Что-то пошло не так, попробуйте позже',
          onRetry: () {},
        ),
      ),
    );

    expect(find.text('Что-то пошло не так, попробуйте позже'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);
    expect(find.byType(TButtonWidget), findsOneWidget);
  });

  testWidgets('нажатие «Повторить» вызывает onRetry', (tester) async {
    var retried = false;

    await tester.pumpWidget(
      wrap(
        TErrorView(
          message: 'Нет подключения к сети',
          onRetry: () => retried = true,
        ),
      ),
    );

    await tester.tap(find.text('Повторить'));
    await tester.pump();

    expect(retried, isTrue);
  });

  testWidgets('retryLabel подменяет подпись кнопки', (tester) async {
    await tester.pumpWidget(
      wrap(
        TErrorView(
          message: 'Ошибка',
          retryLabel: 'Обновить',
          onRetry: () {},
        ),
      ),
    );

    expect(find.text('Обновить'), findsOneWidget);
    expect(find.text('Повторить'), findsNothing);
  });
}
