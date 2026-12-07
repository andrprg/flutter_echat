/// Имя пакета для [AssetBytesLoader] / загрузки SVG-ассетов.
///
/// В корневом приложении значение пустое: ассеты резолвятся как `assets/...`.
/// В Widgetbook (path-зависимость) передайте
/// `--dart-define=ECHAT_ASSET_PACKAGE=flutter_echat`, тогда ключ станет
/// `packages/flutter_echat/assets/...`.
const String kEchatAssetPackage =
    String.fromEnvironment('ECHAT_ASSET_PACKAGE');
