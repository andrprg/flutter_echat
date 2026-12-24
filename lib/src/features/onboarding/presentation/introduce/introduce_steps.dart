import 'package:flutter_echat/src/utils/constants/image_strings.dart';

/// Один слайд карусели Introduce.
///
/// Presentation-данные макета: не entity и не часть [IntroduceState].
class IntroduceStep {
  const IntroduceStep({
    required this.title,
    required this.body,
    required this.artLight,
    required this.artDark,
  });

  /// Заголовок слайда.
  final String title;

  /// Поясняющий текст.
  final String body;

  /// SVG для светлой темы.
  final String artLight;

  /// SVG для тёмной темы.
  final String artDark;

  /// Путь к арту по текущей теме.
  String artFor({required bool isDark}) => isDark ? artDark : artLight;
}

/// Константы четырёх шагов Introduce.
///
/// Индекс в [all] совпадает с `IntroduceState.pageIndex` (`0…3`).
abstract final class IntroduceSteps {

  /// Число слайдов. Controller опирается на него в `next` / `isLastPage`.
  static int get count => all.length;

  /// Индекс последнего слайда.
  static int get lastIndex => count - 1;

  /// Слайды в порядке показа.
  static const List<IntroduceStep> all = [
    IntroduceStep(
      title: 'Групповые чаты',
      body:
          'Общайтесь сразу с несколькими участниками в групповом чате — делитесь моментами, файлами и звонками в одном месте.',
      artLight: TImages.introduceArt1Light,
      artDark: TImages.introduceArt1Dark,
    ),
    IntroduceStep(
      title: 'Видео- и голосовые звонки',
      body:
          'Мгновенно переходите от переписки к видео- и голосовым звонкам — без сторонних сервисов.',
      artLight: TImages.introduceArt2Light,
      artDark: TImages.introduceArt2Dark,
    ),
    IntroduceStep(
      title: 'Шифрование сообщений',
      body:
          'Ваша переписка защищена: сообщения шифруются на всём пути от отправителя до получателя.',
      artLight: TImages.introduceArt3Light,
      artDark: TImages.introduceArt3Dark,
    ),
    IntroduceStep(
      title: 'На любой платформе',
      body:
          'Ваши чаты всегда под рукой — на телефоне, планшете и компьютере.',
      artLight: TImages.introduceArt4Light,
      artDark: TImages.introduceArt4Dark,
    ),
  ];

  /// Слайд по индексу. Индекс должен быть в `0…lastIndex`.
  static IntroduceStep at(int index) => all[index];
}