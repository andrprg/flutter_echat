import 'package:logger/logger.dart';

/// Префикс для фильтрации логов в logcat / IDE, например:
/// `adb logcat | findstr E-Chat`
const logPrefix = '[E-Chat]';

final Logger logger = Logger(
  printer: PrefixPrinter(
    PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 120,
      colors: true,
      printEmojis: true,
    ),
    debug: logPrefix,
    trace: logPrefix,
    info: logPrefix,
    warning: logPrefix,
    error: logPrefix,
    fatal: logPrefix,
  ),
);
