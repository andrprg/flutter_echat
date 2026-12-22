import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_state.dart';
import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_view.dart';
import 'package:flutter_echat/src/shared/widgets/t_logo.dart';
import 'package:flutter_echat/src/utils/constants/image_strings.dart';
import 'package:flutter_echat/src/utils/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_graphics/vector_graphics.dart';

void main() {
  const widthLogo = 88.0;
  const widthLogoEchat = 118.0;
  const widthSlogan = 300.0;

  Future<void> pumpView(
    WidgetTester tester, {
    required LoadingPhase phase,
    String version = '1.2.3',
    Brightness brightness = Brightness.light,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: brightness == Brightness.dark
            ? TAppTheme.darkTheme
            : TAppTheme.lightTheme,
        home: Scaffold(
          body: LoadingView(
            phase: phase,
            version: version,
            widthLogo: widthLogo,
            widthLogoEchat: widthLogoEchat,
            widthSlogan: widthSlogan,
          ),
        ),
      ),
    );
  }

  AnimatedOpacity opacityOf(WidgetTester tester) {
    return tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
  }

  AnimatedScale scaleOf(WidgetTester tester) {
    return tester.widget<AnimatedScale>(find.byType(AnimatedScale));
  }

  AssetBytesLoader loaderOf(WidgetTester tester) {
    return tester.widget<VectorGraphic>(find.byType(VectorGraphic)).loader
        as AssetBytesLoader;
  }

  group('LoadingView Start', () {
    testWidgets('знак приглушён, версия и полный логотип скрыты', (
      tester,
    ) async {
      await pumpView(tester, phase: LoadingPhase.start);

      expect(find.byType(VectorGraphic), findsOneWidget);
      expect(opacityOf(tester).opacity, 0.38);
      expect(scaleOf(tester).scale, 0.96);
      expect(find.byType(ColorFiltered), findsOneWidget);
      final logo = tester.widget<TLogo>(find.byType(TLogo));
      expect(logo.variant, TLogoVariant.mark);
      expect(logo.width, widthLogo);
      expect(find.textContaining('Версия'), findsNothing);
      expect(loaderOf(tester).assetName, TImages.logoLight);
      expect(
        tester.widget<VectorGraphic>(find.byType(VectorGraphic)).width,
        widthLogo,
      );
    });

    testWidgets('в тёмной теме берёт тёмный знак', (tester) async {
      await pumpView(
        tester,
        phase: LoadingPhase.start,
        brightness: Brightness.dark,
      );

      expect(loaderOf(tester).assetName, TImages.logoDark);
    });
  });

  group('LoadingView Middle', () {
    testWidgets('знак в полной яркости, без Done-контента', (tester) async {
      await pumpView(tester, phase: LoadingPhase.middle);

      expect(find.byType(VectorGraphic), findsOneWidget);
      expect(opacityOf(tester).opacity, 1);
      expect(scaleOf(tester).scale, 1);
      final logo = tester.widget<TLogo>(find.byType(TLogo));
      expect(logo.variant, TLogoVariant.mark);
      expect(logo.width, widthLogo);
      expect(find.textContaining('Версия'), findsNothing);
    });
  });

  group('LoadingView Done', () {
    testWidgets('полный логотип, слоган и версия', (tester) async {
      await pumpView(tester, phase: LoadingPhase.done, version: '2.0.1');

      final logo = tester.widget<TLogo>(find.byType(TLogo));
      expect(logo.variant, TLogoVariant.full);
      expect(logo.width, widthLogoEchat);

      expect(find.text('Версия 2.0.1'), findsOneWidget);
      expect(find.byType(AnimatedOpacity), findsNothing);

      final slogan = tester
          .widgetList<VectorGraphic>(find.byType(VectorGraphic))
          .map((graphic) => graphic.loader)
          .whereType<AssetBytesLoader>()
          .map((loader) => loader.assetName);
      expect(slogan, contains(TImages.sloganBubbleLight));

      final sloganLoader = tester
          .widgetList<VectorGraphic>(find.byType(VectorGraphic))
          .map((graphic) => graphic.loader)
          .whereType<AssetBytesLoader>()
          .firstWhere(
            (loader) => loader.assetName == TImages.sloganBubbleLight,
          );
      expect(sloganLoader.packageName, isNull);
    });

    testWidgets('в тёмной теме берёт тёмный слоган', (tester) async {
      await pumpView(
        tester,
        phase: LoadingPhase.done,
        brightness: Brightness.dark,
      );

      final slogan = tester
          .widgetList<VectorGraphic>(find.byType(VectorGraphic))
          .map((graphic) => graphic.loader)
          .whereType<AssetBytesLoader>()
          .map((loader) => loader.assetName);
      expect(slogan, contains(TImages.sloganBubbleDark));
    });
  });
}
