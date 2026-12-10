/// Имена коллекций и пути Firestore (см. docs/firebase-database.md §4).
///
/// DataSources используют эти константы вместо строковых литералов.
abstract final class FirestorePaths {
  static const users = 'users';
  static const userSettings = 'userSettings';
  static const contacts = 'contacts';
  static const blocks = 'blocks';
  static const chats = 'chats';
  static const calls = 'calls';
  static const notifications = 'notifications';
  static const reports = 'reports';

  /// Подколлекция участников чата: `chats/{chatId}/members`.
  static String chatMembers(String chatId) => '$chats/$chatId/members';

  /// Подколлекция сообщений: `chats/{chatId}/messages`.
  static String chatMessages(String chatId) => '$chats/$chatId/messages';

  /// Реакции на сообщение: `chats/{chatId}/messages/{messageId}/reactions`.
  static String messageReactions(String chatId, String messageId) =>
      '$chats/$chatId/messages/$messageId/reactions';

  /// Устройства пользователя: `users/{userId}/devices`.
  static String userDevices(String userId) => '$users/$userId/devices';

  /// Участники звонка: `calls/{callId}/participants`.
  static String callParticipants(String callId) =>
      '$calls/$callId/participants';

  /// Id личного чата: отсортированные UID через `_`.
  static String directChatId(String uidA, String uidB) {
    final ids = [uidA, uidB]..sort();
    return ids.join('_');
  }
}
