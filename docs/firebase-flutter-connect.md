# Подключение Firebase к Flutter (flutter_echat)

Краткая инструкция: как связать проект **flutter_echat** с Firebase на стороне Flutter и нативных платформ.

После подключения переходите к полной настройке сервисов E-Chat: [firebase-setup.md](./firebase-setup.md).  
Схема данных: [firebase-database.md](./firebase-database.md).  
Как смотреть события в Console и в приложении: [firebase-events.md](./firebase-events.md).

---

## Содержание

1. [Что понадобится](#1-что-понадобится)
2. [Проект в Firebase Console](#2-проект-в-firebase-console)
3. [Установка FlutterFire CLI](#3-установка-flutterfire-cli)
4. [Команда flutterfire configure](#4-команда-flutterfire-configure)
5. [Пакеты в pubspec.yaml](#5-пакеты-в-pubspecyaml)
6. [Настройка Android](#6-настройка-android)
7. [Настройка iOS](#7-настройка-ios)
8. [Настройка Web и Windows](#8-настройка-web-и-windows)
9. [Инициализация в main.dart](#9-инициализация-в-maindart)
10. [Проверка подключения](#10-проверка-подключения)
11. [Что дальше](#11-что-дальше)
12. [Частые проблемы](#12-частые-проблемы)

---

## 1. Что понадобится

| Требование | Примечание |
| --- | --- |
| Flutter SDK | Проверка: `flutter doctor` |
| Node.js LTS | Для Firebase CLI (опционально на первом шаге) |
| Аккаунт Google | [Firebase Console](https://console.firebase.google.com/) |
| Android Studio | Эмулятор / устройство Android |
| Visual Studio (workload «Desktop development with C++») | Сборка Windows desktop |
| Браузер (Chrome и т.п.) | Запуск Web |

Текущий идентификатор Android-приложения в проекте:

```
com.andrprg.flutter_echat
```

Файл: `android/app/build.gradle.kts` → `applicationId`.

---

## 2. Проект в Firebase Console

Целевые платформы E-Chat на этом этапе: **Android**, **Windows**, **Web**.  
Один Firebase-проект обслуживает все три клиента — так Auth, Firestore и Storage общие для всех устройств пользователя.

> **Важно про Windows.** В Firebase Console **нет** кнопки «добавить Windows-приложение».  
> Desktop Windows в FlutterFire подключается через **Web App** (отдельное web-приложение в том же проекте).  
> Его создаст `flutterfire configure` при выборе платформы `windows` — вручную в Console регистрировать Windows не нужно.  
> Официально Firebase на Windows рассчитан в первую очередь на **локальную разработку**, не на production-дистрибуцию.

Ручная регистрация приложений в Console **необязательна**, если сразу запускаете `flutterfire configure` (CLI сам создаст Android/Web apps).  
Ниже — полный ручной сценарий: удобно понимать, что появится в проекте, и проверить ID до CLI.

### 2.1. Создать Firebase-проект

1. Откройте [Firebase Console](https://console.firebase.google.com/) и войдите аккаунтом Google.
2. Нажмите **Создать проект** (Create a project) — или откройте уже существующий, если Firebase уже заведён.
3. **Имя проекта** — отображаемое имя, например `E-Chat` или `flutter_echat`.
4. **Project ID** — уникальный ID в Google Cloud (например `echat-flutter` или `echat-flutter-xxxx`).  
   Его можно задать при создании (иконка карандаша рядом с ID). **После создания Project ID не меняется.**  
   Запомните ID: он понадобится в CLI (`--project=...`) и в ссылках Console.
5. Примите условия Firebase (если спросят) → **Продолжить**.
6. **Google Analytics** (рекомендуется включить):
   - для Crashlytics, Remote Config, части отчётов Analytics;
   - можно отключить и включить позже;
   - если включаете — выберите или создайте аккаунт Analytics (часто «Default Account for Firebase»).
7. **Создать проект** → дождитесь провижининга → **Продолжить**.

Откроется **Обзор проекта** (Project overview). Слева — меню продуктов (Build, Run, Analytics…). Пока сервисы (Auth, Firestore…) включать не обязательно — это шаг [firebase-setup.md](./firebase-setup.md). Сейчас нужны только **зарегистрированные приложения**.

### 2.2. Где добавлять приложения

На обзоре проекта в центре — иконки платформ. Либо:

**⚙️ Project settings** (шестерёнка рядом с «Project Overview») → карточка **Your apps** → **Add app**.

Для E-Chat в Console вручную добавляют:

| Платформа в Console | Нужна для E-Chat | Зачем |
| --- | --- | --- |
| **Android** | да | телефон / эмулятор / APK |
| **Web** (`</>`) | да | браузер + **база для Windows** в FlutterFire |
| **iOS** / **Apple** | нет (пока) | пропускаем, если нет сборки под iPhone |
| **Windows** как отдельная кнопка | — | **не существует** в Console |

### 2.3. Добавить Android-приложение

1. На обзоре или в **Add app** выберите иконку **Android**.
2. Заполните поля:

| Поле | Значение для flutter_echat | Комментарий |
| --- | --- | --- |
| **Android package name** | `com.andrprg.flutter_echat` | Должен **совпадать** с `applicationId` в `android/app/build.gradle.kts`. Ошибка в одной букве — отдельное «чужое» приложение в Firebase. |
| **App nickname** (опционально) | `flutter_echat Android` | Только для вас в Console, на рантайм не влияет. |
| **Debug signing certificate SHA-1** | можно **пропустить** сейчас | Нужен позже для Google Sign-In, Phone Auth, Dynamic Links и т.п. Email/Password без SHA-1 работает. |

3. **Register app** (Зарегистрировать приложение).
4. Экран «Скачать `google-services.json`»:
   - можно скачать и положить в `android/app/`;
   - **или пропустить** — файл снова положит `flutterfire configure`.
5. Шаги про Gradle-плагин в мастере Console можно **пропустить** — они расписаны в [§6](#6-настройка-android) этого документа.
6. **Continue to console**.

Проверка: **Project settings** → **Your apps** — видно Android-приложение с package `com.andrprg.flutter_echat`.

#### Как получить SHA-1 позже (когда понадобится)

Debug-сертификат (Windows, PowerShell / cmd из корня проекта или из `android/`):

```bash
cd android
.\gradlew signingReport
```

В выводе ищите вариант `Variant: debug` → строка `SHA1:`.  
В Console: **Project settings** → Android-приложение → **Add fingerprint** → вставьте SHA-1 → Save.  
После добавления fingerprint снова запустите `flutterfire configure` или скачайте обновлённый `google-services.json`.

### 2.4. Добавить Web-приложение

Web нужен и для `flutter run -d chrome`, и как тип приложения, от которого FlutterFire берёт конфиг для **Windows**.

1. **Add app** → иконка **Web** (`</>`).
2. Заполните:

| Поле | Рекомендация | Комментарий |
| --- | --- | --- |
| **App nickname** | `flutter_echat Web` | Удобно отличать от web-app, которое CLI создаст для Windows. |
| **Firebase Hosting** | можно не включать | Hosting настраивается отдельно, для локального `flutter run -d chrome` не обязателен. |

3. **Register app**.
4. Мастер покажет объект конфигурации (`apiKey`, `authDomain`, `projectId`, `appId`, …):

```js
const firebaseConfig = {
  apiKey: "...",
  authDomain: "....firebaseapp.com",
  projectId: "echat-flutter",
  storageBucket: "....appspot.com",
  messagingSenderId: "...",
  appId: "1:...:web:...",
  // measurementId — если Analytics включён
};
```

   Эти значения **не копируйте вручную** в Dart — их заберёт `flutterfire configure` в `lib/firebase_options.dart`.  
   `apiKey` в клиентском конфиге — не секрет сервера; ограничение доступа — через Auth, Security Rules и (для Web) Authorized domains.
5. Шаги «Add Firebase SDK» в мастере для Flutter **можно пропустить** (не ставим скрипты как в чистом JS-проекте; Flutter использует пакеты `firebase_*`).
6. **Continue to console**.

Проверка: в **Your apps** есть Web-приложение с nickname вроде `flutter_echat Web` и `appId` вида `1:….…:web:…`.

#### Authorized domains (на будущее)

Когда включите Authentication:  
**Authentication** → **Settings** → **Authorized domains**.

По умолчанию уже есть `localhost` и `*.firebaseapp.com`.  
Для своего домена (production web) добавьте хост вручную.  
На `flutter run -d chrome` обычно хватает `localhost`.

### 2.5. Windows: что сделать в Console

**Отдельно «Windows app» в Console не создаётся.**

Как это стыкуется с Flutter:

1. При `flutterfire configure` отмечаете платформы: `android`, `web`, `windows`.
2. Для `windows` CLI создаёт (или переиспользует) **ещё одно Web-приложение** в том же Firebase-проекте и пишет его ключи в секцию `windows` файла `firebase_options.dart`.
3. В **Project settings → Your apps** после configure часто видно **два** web-приложения, например:
   - `flutter_echat Web` — браузер;
   - что-то вроде `flutter_echat (windows)` — конфиг для desktop.

Можно заранее создать только одно Web-приложение (§2.4), а второе для Windows оставить CLI.  
Либо создать оба web nickname вручную — не обязательно: CLI справится сам.

Ограничения Windows (иметь в виду):

- Firebase для Flutter на Windows — в основном **dev / локальный запуск** (`flutter run -d windows`);
- не все продукты FlutterFire равноценны mobile/web (ориентир — таблица поддержки на [Firebase for Flutter](https://firebase.google.com/docs/flutter/setup));
- FCM / часть push-сценариев на desktop другие, чем на Android.

Для повседневной разработки E-Chat на Windows (Auth, Firestore, Storage) этого достаточно.

### 2.6. Итоговая картина в Project settings

После ручных шагов (или после `flutterfire configure`) в **⚙️ Project settings** ожидается примерно:

| Приложение | Тип | Идентификатор |
| --- | --- | --- |
| Android | Android | package `com.andrprg.flutter_echat` |
| Web (браузер) | Web | `appId` `…:web:…` |
| Web (для Windows) | Web | второй `…:web:…` (создаёт CLI) |

На вкладках **General**:

- **Project name** / **Project ID** / **Web API Key**;
- **Your apps** — список зарегистрированных клиентов.

Вкладки **Cloud Messaging**, **Service accounts** и т.д. понадобятся позже (FCM, Admin SDK) — см. [firebase-setup.md](./firebase-setup.md).

### 2.7. Нужно ли скачивать конфиги вручную?

| Файл | Платформа | Нужно ли качать вручную |
| --- | --- | --- |
| `google-services.json` | Android | Нет, если сразу §3–4 (`flutterfire configure`) |
| фрагмент `firebaseConfig` | Web | Нет — попадёт в `firebase_options.dart` |
| отдельный файл для Windows | — | Нет; Windows = web-конфиг в `firebase_options.dart` |
| `GoogleService-Info.plist` | iOS | Не нужен, пока нет iOS-таргета |

Ручная загрузка имеет смысл только если CLI недоступен или вы сознательно правите нативный проект без FlutterFire.

### 2.8. Чеклист перед следующим шагом

- [x] Создан Firebase-проект, известен **Project ID** (`flutter-echat-e1a52`)
- [x] (Опционально) зарегистрирован Android с package `com.andrprg.flutter_echat`
- [x] (Опционально) зарегистрировано хотя бы одно Web-приложение
- [x] Понимаете, что Windows = web-app через FlutterFire, отдельной кнопки в Console нет
- [x] Сервисы Auth / Firestore пока можно не трогать — после connect: [firebase-setup.md](./firebase-setup.md)

Дальше: установка CLI и генерация `firebase_options.dart` — [§3](#3-установка-flutterfire-cli) и [§4](#4-команда-flutterfire-configure).

---

## 3. Установка FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
```

Убедитесь, что `%USERPROFILE%\AppData\Local\Pub\Cache\bin` (Windows) есть в `PATH`, иначе команда `flutterfire` не найдётся.

Проверка:

```bash
flutterfire --version
```

Опционально — Firebase CLI (для rules, functions):

```bash
npm install -g firebase-tools
firebase login
```

---

## 4. Команда flutterfire configure

В корне проекта:

```bash
cd d:\MyPrograms\flutter_echat
flutterfire configure
```

Интерактивно:

1. Выберите Firebase-проект из списка (тот, что создали в [§2](#2-проект-в-firebase-console)).
2. Отметьте платформы для E-Chat: **android**, **web**, **windows** (iOS — только если собираете под iPhone).
3. Подтвердите перезапись файлов, если спросит.

Неинтерактивный вариант:

```bash
flutterfire configure --yes --project=<FIREBASE_PROJECT_ID> --platforms=android,web,windows
```

После успешного выполнения появятся:

| Файл | Назначение |
| --- | --- |
| `lib/firebase_options.dart` | Ключи и options для `Firebase.initializeApp` (в т.ч. секции `android` / `web` / `windows`) |
| `android/app/google-services.json` | Конфиг Android |
| `ios/Runner/GoogleService-Info.plist` | Конфиг iOS (только если выбрали ios) |
| `firebase.json` | Конфиг CLI (деплой rules/functions) |

> **Не редактируйте** `firebase_options.dart` вручную — при смене проекта снова запустите `flutterfire configure`.

---

## 5. Пакеты в pubspec.yaml

Минимум для старта — только `firebase_core`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

  firebase_core: ^3.13.0
```

Для E-Chat добавьте пакеты по мере разработки экранов:

```yaml
  firebase_auth: ^5.5.2          # Login
  cloud_firestore: ^5.6.6        # чаты, сообщения, профиль
  firebase_database: ^11.3.4     # online, typing
  firebase_storage: ^12.4.4      # аватары, медиа
  firebase_messaging: ^15.2.4    # push-уведомления
```

Установка:

```bash
flutter pub get
```

Актуальные версии: [pub.dev — FlutterFire](https://firebase.google.com/support/release-notes/flutter).

---

## 6. Настройка Android

### 6.1. Google Services plugin

`android/settings.gradle.kts` — добавьте плагин в блок `plugins`:

```kotlin
plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.11.1" apply false
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
    id("com.google.gms.google-services") version "4.4.2" apply false
}
```

`android/app/build.gradle.kts` — подключите плагин:

```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}
```

### 6.2. minSdk для Firebase Auth

Для Firebase Auth держим **minSdk 23+** (как в roadmap; запас под Play Integrity и провайдеры OAuth):

```kotlin
defaultConfig {
    applicationId = "com.andrprg.flutter_echat"
    minSdk = 23
    // ...
}
```

### 6.3. Проверка файла

Убедитесь, что существует:

```
android/app/google-services.json
```

---

## 7. Настройка iOS

### 7.1. Конфиг

После `flutterfire configure` должен быть файл:

```
ios/Runner/GoogleService-Info.plist
```

### 7.2. CocoaPods

```bash
cd ios
pod install
cd ..
```

### 7.3. Минимальная версия iOS

В `ios/Podfile` обычно достаточно iOS 13+ (FlutterFire подтягивает требования плагинов автоматически).

### 7.4. Запуск

Первый запуск на симуляторе/устройстве:

```bash
flutter run -d ios
```

Для **push-уведомлений (FCM)** на iOS позже понадобятся Push Notifications и APNs key — см. [firebase-setup.md §7](./firebase-setup.md#7-authentication).

---

## 8. Настройка Web и Windows

После `flutterfire configure` с платформами **web** и **windows**:

### 8.1. Web

1. В `web/index.html` FlutterFire может добавить служебные правки — не удаляйте их без нужды.
2. Запуск:

```bash
flutter run -d chrome
```

Для production настройте авторизованные домены:  
Firebase Console → **Authentication** → **Settings** → **Authorized domains** (см. [§2.4](#24-добавить-web-приложение)).

### 8.2. Windows

Отдельного нативного конфиг-файла (как `google-services.json`) нет — используется блок `windows` в `lib/firebase_options.dart` (по сути web-приложение из Firebase).

Запуск:

```bash
flutter run -d windows
```

Убедитесь, что desktop-таргет включён (`flutter config --enable-windows-desktop` при необходимости) и `flutter doctor` не ругается на Windows toolchain.

> Firebase на Windows у FlutterFire ориентирован на **локальную разработку**; не все сервисы паритетны с Android/Web.

---

## 9. Инициализация в main.dart

Firebase нужно инициализировать **до** `runApp`, асинхронно:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}
```

Импорт `firebase_options.dart` — относительный, файл лежит в `lib/`.

### Порядок инициализации других сервисов

Рекомендуемый порядок в `main()` для E-Chat:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // FCM — после core, до runApp
  // await FirebaseMessaging.instance.requestPermission();

  runApp(const MyApp());
}
```

---

## 10. Проверка подключения

### 10.1. Запуск приложения

```bash
flutter clean
flutter pub get
flutter run
```

Ошибок вида `[core/no-app]`, `FirebaseApp not initialized` быть не должно.

### 10.2. Тест Firestore (временный код)

Добавьте в `main()` после инициализации или на кнопку:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> testFirebase() async {
  final doc = FirebaseFirestore.instance.collection('_ping').doc('test');
  await doc.set({
    'ok': true,
    'at': FieldValue.serverTimestamp(),
  });
  debugPrint('Firebase Firestore: OK');
}
```

В [Firebase Console](https://console.firebase.google.com/) → **Firestore** → коллекция `_ping` должна появиться после вызова (если Firestore уже создан и rules разрешают запись).

### 10.3. Лог в консоли

При успешной инициализации FlutterFire не выводит отдельное сообщение — главный признак: приложение стартует без исключений из `firebase_core`.

---

## 11. Что дальше

Firebase **подключён** к Flutter, когда есть:

- [x] `lib/firebase_options.dart`
- [x] `Firebase.initializeApp` в `main.dart`
- [x] нативные / платформенные конфиги (Android `google-services.json`; Web/Windows — в `firebase_options.dart`)
- [x] пакет `firebase_core` в `pubspec.yaml`
- [x] Android: Google Services plugin + `minSdk = 23`

Дальнейшие шаги для E-Chat (отдельный документ):

| Шаг | Документ |
| --- | --- |
| Auth (Email/Password), Firestore, Storage, FCM, rules | [firebase-setup.md](./firebase-setup.md) |
| Регистрация (Email/Password + `users`) | [firebase-registration.md](./firebase-registration.md) |
| Коллекции и поля | [firebase-database.md](./firebase-database.md) |
| Отслеживание событий | [firebase-events.md](./firebase-events.md) |

Краткий порядок:

1. В Console включить **Authentication → Email/Password**
2. Создать **Firestore** и **Storage**
3. Задеплоить rules: `firebase deploy --only firestore:rules,storage`
4. Реализовать экраны Login → Profile

---

## 12. Частые проблемы

| Ошибка | Решение |
| --- | --- |
| `flutterfire: command not found` | `dart pub global activate flutterfire_cli`, добавить Pub Cache в PATH |
| `No Firebase App '[DEFAULT]' has been created` | Вызовите `Firebase.initializeApp` до использования любого Firebase API |
| `MissingPluginException` | `flutter clean`, пересборка; на iOS — `pod install` |
| Android: `File google-services.json is missing` | Запустите `flutterfire configure` снова |
| Android: `minSdkVersion X cannot be smaller than 23` | Установите `minSdk = 23` в `build.gradle.kts` |
| iOS: build failed после Firebase | `cd ios && pod deintegrate && pod install` |
| `firebase_options.dart` не найден | Импорт: `import 'firebase_options.dart';` (файл в `lib/`) |
| Разные проекты на Android и iOS | Один `flutterfire configure`, один Firebase project |

---

## Шпаргалка команд

```bash
# Подключение / обновление конфигов
flutterfire configure

# Зависимости
flutter pub get

# Запуск
flutter run

# iOS pods
cd ios && pod install && cd ..
```

---

## Связанные ссылки

- [Официальная документация: Add Firebase to Flutter](https://firebase.google.com/docs/flutter/setup)
- [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup#install-cli)
- [firebase-setup.md](./firebase-setup.md) — настройка сервисов под E-Chat
- [firebase-registration.md](./firebase-registration.md) — регистрация Email/Password + профиль
- [firebase-database.md](./firebase-database.md) — структура Firestore
- [firebase-events.md](./firebase-events.md) — Console, логи Functions, Analytics
