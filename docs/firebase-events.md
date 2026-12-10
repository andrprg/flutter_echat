# Отслеживание событий Firebase — E-Chat

Как смотреть, что происходит в Firebase во время разработки и в production: записи в базу, Auth, realtime-подписки в приложении, аналитика; логи Cloud Functions — только если CF уже задеплоены (фаза 9).

В Firebase **нет одной кнопки «все события»**. Инструмент выбирают по типу события.

> **MVP.** `lastMessage`, `unreadCount`, `userSettings` пишет клиент — смотрите **Firestore → Data**, не Functions Logs.  
> **Настройка сервисов:** [firebase-setup.md](./firebase-setup.md)  
> **Схема данных:** [firebase-database.md](./firebase-database.md)  
> **Подключение Flutter:** [firebase-flutter-connect.md](./firebase-flutter-connect.md)  
> **Архитектура:** [architecture.md](./architecture.md) · [roadmap.md](./roadmap.md)

---

## Содержание

1. [Карта: что где смотреть](#1-карта-что-где-смотреть)
2. [Живые данные в Console](#2-живые-данные-в-console)
3. [Логи Cloud Functions (после MVP)](#3-логи-cloud-functions-после-mvp)
4. [Подписки из Flutter](#4-подписки-из-flutter)
5. [Firebase Analytics](#5-firebase-analytics)
6. [Crashlytics](#6-crashlytics)
7. [Аудит (Cloud Audit Logs)](#7-аудит-cloud-audit-logs)
8. [Эмулятор](#8-эмулятор)
9. [Сценарии E-Chat](#9-сценарии-e-chat)
10. [Практика для команды](#10-практика-для-команды)
11. [Типичные ошибки](#11-типичные-ошибки)

---

## 1. Карта: что где смотреть

| Тип события | Где смотреть | Когда нужно |
| --- | --- | --- |
| Документ создан / изменён / удалён | **Firestore → Data** | Отладка чатов, профилей, сообщений |
| Пользователь зарегистрировался | **Authentication → Users** | Login / Register |
| Online, last seen, «печатает» | **Realtime Database → Data** | Presence / typing |
| Загрузка аватара, медиа | **Storage** | Файлы и URL в `users.photoUrl` |
| `lastMessage`, `unreadCount` (MVP) | **Firestore → Data** | Клиентский batch после `sendMessage` / mark-as-read |
| Триггеры CF / FCM (после фазы 9) | **Functions → Logs** | Когда агрегаты перенесены на сервер |
| Пользователь открыл чат, отправил сообщение | **Analytics → Events** / **DebugView** | Воронки, продукт (не отладка БД) |
| Падение приложения | **Crashlytics** | Стабильность |
| Кто именно записал документ | **Google Cloud → Audit Logs** | Расследования, не повседневная разработка |

---

## 2. Живые данные в Console

Откройте [Firebase Console](https://console.firebase.google.com/) → проект E-Chat.

После действия в приложении документ должен появиться **сразу**. Это основной способ отладки MVP.

### 2.1. Firestore

**Firestore Database → Data**

| Действие в приложении | Что проверить |
| --- | --- |
| Регистрация | `users/{uid}`, `userSettings/{uid}` |
| Создание личного чата | `chats/{sorted(uidA_uidB)}`, `members/{uid}` |
| Отправка сообщения | `chats/{chatId}/messages/{messageId}` + `chats.lastMessage` / `lastMessageAt` + `members/{peer}.unreadCount` (тот же клиентский batch) |
| Mark-as-read | `members/{me}.unreadCount` → 0 (+ `readBy` у сообщений) |
| Звонок | `calls/{callId}` |
| Add Friend | `contacts/{uid}/items/{peerId}` |

Вкладка **Usage** показывает объём чтений/записей — полезно, если неожиданно растёт счёт.

Фильтры в Console ограничены: сложные запросы (`participantIds array-contains` + `orderBy`) удобнее проверять из приложения или эмулятора.

### 2.2. Authentication

**Authentication → Users**

- появился пользователь;
- `uid` совпадает с `users/{uid}` в Firestore;
- провайдер — Email/Password.

**Authentication → Settings → Authorized domains** — если web-сборка или OAuth/email-link провайдеры падают на домене.

### 2.3. Realtime Database

**Realtime Database → Data**

| Путь | Смысл |
| --- | --- |
| `/status/{uid}` | `online`, `lastSeen` |
| `/typing/{chatId}/{uid}` | индикатор «печатает» |

Значения должны меняться при открытии/закрытии приложения и при наборе текста. Если узел пустой — клиент не пишет в RTDB или rules отклоняют запись.

### 2.4. Storage

**Storage → Files**

После загрузки аватара: объект в бакете и URL в `users.photoUrl`. При `PERMISSION_DENIED` смотрите `storage.rules` в [firebase-setup.md](./firebase-setup.md).

---

## 3. Логи Cloud Functions (после MVP)

На MVP функции **не** деплоятся: если `messages` есть, а `lastMessage` пустой — смотрите клиентский batch и [firestore.rules](./firebase-setup.md#83-правила-безопасности), не Functions Logs.

Когда CF подключены ([roadmap.md](./roadmap.md) фаза 9, [firebase-setup.md §12](./firebase-setup.md#12-cloud-functions-опционально-фаза-9)):

| Функция | Триггер | Что должно быть в логе |
| --- | --- | --- |
| `createUserSettings` / `onUserCreated` | Auth create / `users/{uid}` | создан `userSettings` |
| `onChatMessageCreated` | `chats/{chatId}/messages/{messageId}` onCreate | обновлены `lastMessage`, `unreadCount`; FCM |
| `onCallCreated` | `calls/{id}` onCreate | FCM «входящий звонок» |

### 3.1. Console

**Build → Functions → Logs** (или **Functions** → конкретная функция → **Logs**).

Ищите по имени функции, `chatId`, `uid`, уровню `Error`.

### 3.2. CLI

```bash
firebase functions:log
```

Только одна функция:

```bash
firebase functions:log --only onChatMessageCreated
```

Следить в реальном времени:

```bash
firebase functions:log --only onChatMessageCreated -n 50
```

### 3.3. Google Cloud Logging

**Google Cloud Console → Logging → Logs Explorer**, фильтр:

```
resource.type="cloud_function"
```

Или для Functions 2nd gen:

```
resource.type="cloud_run_revision"
```

Пример: ошибки конкретной функции за последний час:

```
resource.type="cloud_function"
resource.labels.function_name="onChatMessageCreated"
severity>=ERROR
```

В лог функции пишите `chatId` / `messageId` — без них разбирать fan-out неудобно.

---

## 4. Подписки из Flutter

Клиент не «мониторит Firebase целиком», а **подписывается на коллекции**. По [architecture.md](./architecture.md) это живёт в **DataSource**, не в виджете. UI получает `Stream` через Repository (`Stream<Either<Failure, T>>`).

### 4.1. Firestore `snapshots()`

```dart
FirebaseFirestore.instance
    .collection('chats')
    .doc(chatId)
    .collection('messages')
    .orderBy('createdAt')
    .snapshots()
    .listen((snapshot) {
      for (final change in snapshot.docChanges) {
        switch (change.type) {
          case DocumentChangeType.added:
            // новое сообщение
            break;
          case DocumentChangeType.modified:
            // edit, readBy, status
            break;
          case DocumentChangeType.removed:
            // удаление
            break;
        }
      }
    });
```

Список чатов:

```dart
FirebaseFirestore.instance
    .collection('chats')
    .where('participantIds', arrayContains: uid)
    .orderBy('lastMessageAt', descending: true)
    .snapshots();
```

Для этого запроса нужен составной индекс — см. [firebase-setup.md](./firebase-setup.md).

### 4.2. Realtime Database

```dart
FirebaseDatabase.instance.ref('status/$uid').onValue.listen((event) {
  final online = event.snapshot.child('online').value == true;
});
```

Typing: `/typing/{chatId}/{uid}`.

### 4.3. Auth

```dart
FirebaseAuth.instance.authStateChanges().listen((user) {
  // null — выход; User — сессия
});
```

### 4.4. Правила слоя data

1. Прямых вызовов Firestore/RTDB из `presentation` нет.
2. Исключения Firebase ловятся только в DataSource и мапятся в `Failure`.
3. `listen` без отмены подписки даёт утечки. В Riverpod отмена — через `ref.onDispose` у провайдера стрима.

---

## 5. Firebase Analytics

Это **не** «что случилось в базе», а **что сделал пользователь**: открыл чат, отправил сообщение, начал звонок.

В [roadmap.md](./roadmap.md) Analytics — опционально (фаза 7). Для отладки Firestore/Functions не нужен.

### 5.1. Подключение

Пакет: `firebase_analytics`. Google Analytics включают при создании проекта Firebase (или позже в Console).

```dart
await FirebaseAnalytics.instance.logEvent(
  name: 'message_sent',
  parameters: {
    'chat_type': 'direct', // direct | group
  },
);
```

Имена: `snake_case`, до 40 символов. Не кладите в параметры телефоны, uid, текст сообщений.

Рекомендуемые события E-Chat (когда подключите Analytics):

| Событие | Когда |
| --- | --- |
| `sign_up` / `login` | успешная авторизация |
| `message_sent` | исходящее сообщение |
| `chat_opened` | вход в conversation |
| `call_started` | исходящий звонок |
| `friend_added` | Add Friend |

### 5.2. Где смотреть

| Экран Console | Задержка |
| --- | --- |
| **Analytics → DebugView** | секунды (только debug-устройства) |
| **Analytics → Events** | обычно несколько часов |

DebugView — для проверки, что событие уходит. Events — для воронок в production.

### 5.3. Debug-режим

**Android** (package из проекта: `com.andrprg.flutter_echat`):

```bash
adb shell setprop debug.firebase.analytics.app com.andrprg.flutter_echat
```

Снять:

```bash
adb shell setprop debug.firebase.analytics.app .none.
```

**iOS:** в схеме Xcode → Run → Arguments Passed On Launch:

```
-FIRDebugEnabled
```

После этого события появляются в **Analytics → DebugView**.

---

## 6. Crashlytics

Отдельно от Analytics: **падения** и non-fatal, не бизнес-события.

Пакет: `firebase_crashlytics`. Отчёты: Console → **Crashlytics**.

Для отладки «сообщение не записалось в Firestore» Crashlytics не помогает — смотрите Firestore Data и Functions Logs.

---

## 7. Аудит (Cloud Audit Logs)

Журнал «кто записал документ» (сервисный аккаунт функции vs клиент).

**Google Cloud → IAM & Admin → Audit Logs** → включить Data Access для Cloud Firestore.

Особенности:

- платно и шумно на объёме чата;
- для повседневной разработки не включают;
- имеет смысл при расследовании «кто изменил `unreadCount` в обход rules».

---

## 8. Эмулятор

Локально, без затрагивания production.

```bash
firebase emulators:start
```

UI обычно: [http://localhost:4000](http://localhost:4000) — Firestore, Auth, Functions, RTDB, Storage, логи функций.

Flutter указывает на эмулятор через `useFirestoreEmulator`, `useAuthEmulator` и т.д. (только debug). Схема та же: действие в приложении → документ в Emulator UI → лог функции во вкладке Logs.

---

## 9. Сценарии E-Chat

### 9.1. Отправка сообщения 1:1

1. В приложении отправить текст.
2. **Firestore → Data** → `chats/{chatId}/messages/{id}` — документ есть, `senderId`, `text`, `createdAt`.
3. Документ `chats/{chatId}`: обновлены `lastMessage`, `lastMessageAt` (тот же клиентский batch).
4. У получателя вырос `members/{peerUid}.unreadCount`.
5. Получатель: новое сообщение в `snapshots()` (in-app); background FCM — не MVP.

Если шаг 2 есть, а 3–4 нет — batch неполный, `PERMISSION_DENIED` в rules или ошибка в DataSource.

### 9.2. Регистрация (Email/Password)

1. **Authentication → Users** — новый пользователь, Email.
2. Firestore: `users/{uid}`, `userSettings/{uid}` — оба с клиента после User Information.

Как реализовать этот поток в коде (слои, DataSource, guard): [firebase-registration.md](./firebase-registration.md).

### 9.3. Online / typing

1. Открыть чат — `/status/{uid}.online == true`.
2. Свернуть приложение — `online == false`, обновился `lastSeen`.
3. Печать — `/typing/{chatId}/{uid}` появляется и исчезает.

### 9.4. Входящий звонок

1. `calls/{id}` со статусом `ringing`.
2. На MVP: оба online → in-app / local notification по документу `calls`.
3. После фазы 9: лог `onCallCreated` + data-push FCM.

---

## 10. Практика для команды

| Этап | Чем пользоваться |
| --- | --- |
| MVP, отладка чатов и auth | Firestore Data + Auth Users + RTDB Data |
| `lastMessage` / `unreadCount` (MVP) | Firestore Data + логи DataSource / `PERMISSION_DENIED` |
| CF / background FCM (фаза 9) | Functions Logs |
| Экраны в реальном времени | `snapshots()` / `onValue` в DataSource |
| Локальная разработка без квоты | Emulator UI (`localhost:4000`) |
| Воронки продукта | Analytics + DebugView |
| Падения | Crashlytics |
| «Кто изменил документ» | Audit Logs (редко) |

Не подключайте Analytics, чтобы понять, почему не создался документ. Сначала Console Data (и rules).

---

## 11. Типичные ошибки

| Симптом | Что проверить |
| --- | --- |
| В приложении сообщение есть, в Console нет | Другой Firebase project; смотрите `firebase_options.dart` |
| Документ в `messages` есть, `lastMessage` пустой | Клиентский batch; rules на `chats` update (`lastMessage`); смотрите ошибку в DataSource |
| `PERMISSION_DENIED` | [firestore.rules](./firebase-setup.md#83-правила-безопасности); пользователь авторизован; участник ли чата |
| `snapshots()` молчит | Индекс; `arrayContains` + `orderBy`; rules на read |
| Analytics пустой в Events | Задержка часов; для проверки — DebugView |
| DebugView пустой | Не включён debug на устройстве (`adb setprop` / `-FIRDebugEnabled`) |
| Functions Logs пустые | На MVP ожидаемо (CF нет); после фазы 9 — деплой / Blaze / путь триггера |
| RTDB не меняется | Rules `/status`, `/typing`; клиент пишет не тот путь |

---

## Связанные документы

- [firebase-setup.md](./firebase-setup.md) — Auth, Firestore, клиентские агрегаты, опционально Functions
- [firebase-registration.md](./firebase-registration.md) — реализация регистрации
- [firebase-database.md](./firebase-database.md) — коллекции; CF — backlog §10
- [firebase-flutter-connect.md](./firebase-flutter-connect.md) — инициализация SDK
- [architecture_echat.md](./architecture_echat.md) — DataSource, стримы, без Firebase в UI
- [roadmap.md](./roadmap.md) — фазы 1–3 (клиент), фаза 9 (CF)

Официально:

- [Firestore listen](https://firebase.google.com/docs/firestore/query-data/listen)
- [Cloud Functions logging](https://firebase.google.com/docs/functions/writing-and-viewing-logs)
- [Analytics DebugView](https://firebase.google.com/docs/analytics/debugview)
- [Firebase Emulator Suite](https://firebase.google.com/docs/emulator-suite)
