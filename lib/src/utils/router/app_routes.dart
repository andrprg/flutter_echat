/// Имена маршрутов приложения (согласованы с путями в `app_router.dart`).
///
/// Отдельный файл без импортов экранов — UI state и фичи могут
/// ссылаться на [AppRoute] без циклической зависимости с конфигом роутера.
enum AppRoute {
  /// Splash холодного старта.
  loading, // /loading

  /// Карусель Introduce (после Loading, если онбординг ещё не видели).
  introduce, // /introduce

  login, // /login
  register, // /register
  profile, // /profile
  profileEdit, // /profile/edit
  chats, // /chats
  chatThread, // /chats/:id
  groups, // /groups
  groupThread, // /groups/:id
  groupInfo, // /groups/:id/info
  createGroup, // /groups/create
  more, // /more
}
