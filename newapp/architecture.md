# Архитектура приложения Smart Scanner AI

Документ фиксирует целевую архитектуру Flutter-приложения **smart_scanner** — офлайн-сканера чеков и счетов (см. [smart_scanner_ai_roadmap.md](./smart_scanner_ai_roadmap.md), [competitors.md](./competitors.md)). Подход и правила совпадают с [architecture_echat.md](../docs/architecture_echat.md): feature-first, smart / dumb, `Either<Failure, T>` на границе domain ↔ data.

| Технология | Роль |
| --- | --- |
| **Riverpod 3** + **аннотации** (`riverpod_annotation`) | DI, state management, реактивность UI |
| **Freezed** | Immutable-модели, sealed `Failure`, `copyWith` |
| **fpdart** | `Either`, `Option`, `TaskEither`, Do-нотация |
| **go_router** | Декларативная навигация, redirect онбординга |
| **Drift** | Локальная БД SQLite + FTS5 |

Главное отличие от E-Chat: **нет сети и бэкенда**. Источники данных — ML Kit (сканер, OCR, QR), файловая система, Drift и SharedPreferences.

---

## 1. Принципы

1. **Feature-first** — код группируется по фичам (`scanner`, `recognition`, `documents`, `backup`, `settings`).
2. **Однонаправленный поток** — UI → Notifier → Repository → DataSource → ML Kit / Drift / файлы.
3. **Immutable** — entity, Failure, DTO и UI state на Freezed.
4. **Явные ошибки** — репозитории возвращают `Future<Either<Failure, T>>` / `Stream<Either<Failure, T>>`, исключения перехватываются только в DataSource.
5. **Smart / Dumb** — `*_screen.dart` читает Riverpod и передаёт props; `*_view.dart` и `t_*.dart` только рисуют.
6. **SDK изолированы** — ML Kit, Drift, `image_picker`, `pdf`, `pdfrx`, `share_plus`, `archive`, SharedPreferences используются только в `data/datasources/`.
7. **Заменяемый ML** — OCR, QR и извлечение полей скрыты за интерфейсами. Переход с ML Kit на Tesseract или с правил на модель не трогает domain и presentation.
8. **Приватность по умолчанию** — файлы только во внутреннем хранилище приложения, ни одного сетевого вызова.
9. **QR важнее OCR** — поля из фискального QR (сумма, дата, ФН/ФД/ФП) имеют `confidence: 1.0` и не перезаписываются OCR-правилами.

**Целевые форм-факторы:** phone (основной), tablet (≥600 dp). Desktop и web не поддерживаются: ML Kit Document Scanner работает только на Android.

---

## 2. Слои

```
┌─────────────────────────────────────────────────────────┐
│  PRESENTATION                                           │
│  Smart screens → Dumb views / T-widgets                 │
│  @riverpod Notifiers (UI state), providers              │
└──────────────────────────┬──────────────────────────────┘
                           │ ref.read / ref.watch
┌──────────────────────────▼──────────────────────────────┐
│  APPLICATION (optional)                                 │
│  Use cases — только если логика reused в 2+ features    │
└──────────────────────────┬──────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────┐
│  DOMAIN                                                 │
│  Entities (Freezed), Repository interfaces, Failures    │
└──────────────────────────┬──────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────┐
│  DATA                                                   │
│  Repository impl, DTO, DataSources, extractors          │
└──────────────────────────┬──────────────────────────────┘
                           │
   ML Kit · Drift/SQLite · файлы · SharedPreferences · ZIP
```

| Слой | Зависит от | Не знает о |
| --- | --- | --- |
| **Presentation (smart)** | Domain, Riverpod, go_router | ML Kit, Drift, DTO |
| **Presentation (dumb)** | Flutter widgets, domain entities (read-only props) | Riverpod, Repository, SDK, breakpoints |
| **Domain** | fpdart, Freezed | Flutter, Riverpod, SDK |
| **Data** | Domain, SDK | Widgets, Notifiers, Riverpod |

---

## 3. Фичи и зависимости между ними

| Feature | Ответственность | Зависит от |
| --- | --- | --- |
| `onboarding` | Экраны «всё на устройстве», флаг `onboardingSeen` | — |
| `documents` | **Владелец данных:** `Document`, `ExtractedField`, `Category`, архив, поиск, карточка, экспорт PDF/CSV, файлы | — |
| `scanner` | Системный сканер, Photo Picker, «Поделиться», PDF → черновик | `documents` (domain) |
| `recognition` | QR чека + OCR + правила полей + подсказка категории + экран проверки | `documents` (domain) |
| `backup` | Экспорт / восстановление ZIP, напоминание о бэкапе | `documents` (domain) |
| `settings` | Валюта, категории, privacy, «Удалить все данные», о приложении | `documents` (domain), `backup` (навигация) |

```
onboarding

scanner ─────┐
recognition ─┼──► documents (domain)
backup ──────┤
settings ────┘      settings → /settings/backup (маршрут, без импорта backup)
```

**Правило:** `documents` не импортирует другие фичи. Переход из карточки на повторное распознавание — через `/review/:id`. Из настроек в бэкап — через `/settings/backup`. Так граф остаётся ацикличным.

---

## 4. Маршруты (go_router)

| Путь | Экран | Feature | Где |
| --- | --- | --- | --- |
| `/introduce` | `IntroduceScreen` | onboarding | вне shell |
| `/documents` | `ArchiveScreen` | documents | shell, вкладка 1 |
| `/documents/:id` | `DocumentDetailScreen` | documents | поверх shell |
| `/scan?source=camera\|gallery\|share` | `ScanScreen` | scanner | поверх shell |
| `/review/:id` | `ReviewScreen` | recognition | поверх shell |
| `/settings` | `SettingsScreen` | settings | shell, вкладка 2 |
| `/settings/privacy` | `PrivacyScreen` | settings | поверх shell |
| `/settings/categories` | `CategoriesScreen` | settings | поверх shell |
| `/settings/backup` | `BackupScreen` | backup | поверх shell |

- **Redirect:** если `onboardingSeen == false`, любой путь ведёт на `/introduce`.
- **Shell:** `StatefulShellRoute.indexedStack` с двумя ветками (Документы, Настройки). Bottom bar на phone, rail на tablet — выбор в `nav_shell.dart` по `appBreakpointProvider`.
- **Сценарий сканирования:** FAB → `push('/scan?source=camera')` → системный сканер → черновик → `pushReplacement('/review/$id')` → «Сохранить» → `go('/documents/$id')`. Если найден дубль по ФН+ФД+ФП → диалог и `go('/documents/$existingId')`.
- **«Поделиться»:** cold/warm start → intent → `push('/scan?source=share')` с путями входящих файлов.

---

## 5. Структура каталогов

```
lib/
├── main.dart                        # ProviderScope, SharedPreferences, слушатель share-intent
└── src/
    ├── app.dart                     # SmartScannerApp: MaterialApp.router, тема, router
    │
    ├── utils/
    │   ├── exceptions/
    │   │   └── failures.dart        # sealed Failure + displayMessage
    │   ├── constants/
    │   │   ├── colors.dart          # TColors
    │   │   ├── sizes.dart           # TSizes
    │   │   ├── breakpoints.dart     # AppBreakpoint (phone / tablet), TBreakpoints
    │   │   ├── storage_keys.dart    # ключи SharedPreferences
    │   │   └── default_categories.dart  # 10 встроенных категорий (id, имя, иконка, цвет)
    │   ├── database/                # Drift — только из data/
    │   │   ├── app_database.dart    # @DriftDatabase: таблицы, миграции, FTS5
    │   │   ├── tables/
    │   │   │   ├── documents_table.dart        # id, type, status, categoryId, fiscalFn/Fd/Fp (unique), createdAt…
    │   │   │   ├── document_pages_table.dart   # documentId, index, imagePath, width, height
    │   │   │   ├── extracted_fields_table.dart # documentId, kind, autoValue, userValue, confidence, source, box
    │   │   │   ├── categories_table.dart       # id, name, iconKey, colorArgb, isBuiltin, isHidden, sortOrder
    │   │   │   ├── merchant_category_map_table.dart # normalizedMerchant / inn → categoryId (правки пользователя)
    │   │   │   └── documents_fts.dart          # FTS5: recognizedText, merchant
    │   │   └── migrations/
    │   │       └── schema_versions.dart
    │   ├── formatters/
    │   │   ├── money_formatter.dart
    │   │   ├── date_formatter.dart
    │   │   └── merchant_normalizer.dart # trim, upper, убрать ООО/ИП/кавычки для словаря
    │   ├── helpers/
    │   ├── logging/
    │   ├── theme/
    │   │   ├── theme.dart           # TAppTheme (light / dark)
    │   │   └── widget_themes/
    │   │       ├── appbar_theme.dart
    │   │       ├── bottom_navigator_bar_theme.dart
    │   │       ├── navigation_rail_theme.dart
    │   │       ├── elevated_button_theme.dart
    │   │       ├── chip_theme.dart
    │   │       ├── snack_bar_theme.dart
    │   │       ├── text_field_theme.dart
    │   │       └── text_theme.dart
    │   ├── validators/
    │   ├── router/
    │   │   ├── app_router.dart      # GoRouter tree, AppRoute, redirect онбординга
    │   │   └── nav_shell.dart       # SMART: bottom bar (phone) / rail (tablet)
    │   └── providers/
    │       ├── app_breakpoint_provider.dart
    │       ├── app_router_provider.dart
    │       ├── app_database_provider.dart
    │       ├── shared_preferences_provider.dart
    │       └── error_banner_provider.dart
    │
    ├── shared/
    │   ├── widgets/
    │   │   ├── t_bottom_nav_bar.dart
    │   │   ├── t_navigation_rail.dart
    │   │   ├── t_primary_button.dart
    │   │   ├── t_empty_state.dart
    │   │   ├── t_confidence_badge.dart
    │   │   ├── t_document_thumbnail.dart
    │   │   ├── t_category_chip.dart         # TCategoryChip — иконка + имя
    │   │   ├── t_loading_overlay.dart
    │   │   └── t_error_banner_widget.dart
    │   └── layouts/
    │       ├── max_width_box.dart
    │       └── two_pane.dart
    │
    └── features/
        ├── onboarding/
        │   ├── domain/repositories/onboarding_repository.dart
        │   ├── data/
        │   │   ├── datasources/onboarding_local_datasource.dart
        │   │   └── repositories/onboarding_repository_impl.dart
        │   └── presentation/
        │       ├── providers/onboarding_repository_provider.dart
        │       └── introduce/
        │           ├── introduce_screen.dart    # SMART
        │           ├── introduce_view.dart      # DUMB: скан → QR/поля → приватность+бэкап
        │           ├── introduce_controller.dart
        │           └── introduce_state.dart
        │
        ├── documents/                           # владелец данных; не импортирует другие фичи
        │   ├── domain/
        │   │   ├── entities/
        │   │   │   ├── document.dart            # + Option categoryId, Option FiscalIdentity
        │   │   │   ├── document_page.dart
        │   │   │   ├── document_type.dart       # receipt / invoice
        │   │   │   ├── document_status.dart     # draft / recognized / confirmed
        │   │   │   ├── extracted_field.dart
        │   │   │   ├── field_kind.dart          # merchant, date, total, vat, currency, number, issuer, inn
        │   │   │   ├── field_box.dart
        │   │   │   ├── fiscal_identity.dart     # fn, fd, fp — ключ дедупликации
        │   │   │   ├── category.dart            # id, name, iconKey, color, isBuiltin, isHidden
        │   │   │   ├── document_filter.dart     # query, type, categoryId, dateRange, amountRange
        │   │   │   └── export_format.dart       # pdf / csv
        │   │   └── repositories/
        │   │       ├── document_repository.dart # + findByFiscalIdentity, createDraftFromFiles
        │   │       ├── category_repository.dart # watchAll, upsert, hide, suggestForMerchant, remember
        │   │       └── export_repository.dart
        │   ├── data/
        │   │   ├── datasources/
        │   │   │   ├── document_local_datasource.dart
        │   │   │   ├── document_files_local_datasource.dart
        │   │   │   ├── category_local_datasource.dart
        │   │   │   ├── pdf_export_local_datasource.dart
        │   │   │   ├── csv_export_local_datasource.dart  # колонка category
        │   │   │   └── share_local_datasource.dart
        │   │   ├── dto/
        │   │   │   ├── document_dto.dart
        │   │   │   ├── extracted_field_dto.dart
        │   │   │   └── category_dto.dart
        │   │   └── repositories/
        │   │       ├── document_repository_impl.dart
        │   │       ├── category_repository_impl.dart
        │   │       └── export_repository_impl.dart
        │   └── presentation/
        │       ├── providers/
        │       │   ├── document_repository_provider.dart
        │       │   ├── category_repository_provider.dart
        │       │   └── export_repository_provider.dart
        │       ├── shell/
        │       │   └── documents_shell_screen.dart
        │       ├── archive/
        │       │   ├── archive_screen.dart
        │       │   ├── archive_view.dart        # + чип категории в фильтре
        │       │   ├── archive_controller.dart
        │       │   └── archive_state.dart
        │       ├── document_detail/
        │       │   ├── document_detail_screen.dart
        │       │   ├── document_detail_view.dart    # + категория, фискальные номера
        │       │   ├── document_detail_controller.dart
        │       │   └── document_detail_state.dart
        │       └── widgets/
        │           ├── t_document_list_tile.dart    # превью, merchant, сумма, дата, категория
        │           ├── t_filter_chips.dart
        │           ├── t_field_row.dart
        │           └── t_export_sheet.dart
        │
        ├── scanner/                             # камера / галерея / share / PDF → черновик
        │   ├── domain/
        │   │   ├── entities/
        │   │   │   ├── scan_source.dart         # camera / gallery / share
        │   │   │   ├── scanned_pages.dart       # пути изображений (+ опционально текст PDF)
        │   │   │   └── shared_payload.dart      # пути входящих файлов из intent
        │   │   └── repositories/
        │   │       └── scanner_repository.dart  # scan / importShare → Option<ScannedPages>
        │   ├── data/
        │   │   ├── datasources/
        │   │   │   ├── document_scanner_local_datasource.dart # google_mlkit_document_scanner
        │   │   │   ├── image_picker_local_datasource.dart     # image_picker
        │   │   │   ├── share_intent_local_datasource.dart     # receive_sharing_intent
        │   │   │   └── pdf_import_local_datasource.dart       # pdfrx: страницы → PNG + текстовый слой
        │   │   └── repositories/
        │   │       └── scanner_repository_impl.dart
        │   └── presentation/
        │       ├── providers/
        │       │   └── scanner_repository_provider.dart
        │       └── scan/
        │           ├── scan_screen.dart         # SMART: source из query; share-пути из extra
        │           ├── scan_view.dart
        │           ├── scan_controller.dart     # scan/import → createDraft; PDF → страницы
        │           └── scan_state.dart
        │
        ├── recognition/                         # QR + OCR + поля + категория + проверка
        │   ├── domain/
        │   │   ├── entities/
        │   │   │   ├── ocr_result.dart
        │   │   │   ├── ocr_block.dart
        │   │   │   ├── ocr_line.dart
        │   │   │   ├── fiscal_data.dart         # dateTime, total, FiscalIdentity, SettlementType
        │   │   │   ├── settlement_type.dart     # income / incomeReturn / expense / expenseReturn
        │   │   │   └── recognition_result.dart  # ocr, Option fiscal, fields, Option type, Option categoryId
        │   │   ├── repositories/
        │   │   │   └── recognition_repository.dart
        │   │   └── services/
        │   │       ├── field_extractor.dart
        │   │       └── fiscal_qr_parser.dart    # interface: parse(raw) → Option<FiscalData>
        │   ├── data/
        │   │   ├── datasources/
        │   │   │   ├── ocr_local_datasource.dart
        │   │   │   ├── mlkit_ocr_local_datasource.dart
        │   │   │   ├── tesseract_ocr_local_datasource.dart
        │   │   │   └── barcode_local_datasource.dart      # google_mlkit_barcode_scanning
        │   │   ├── dto/
        │   │   │   └── ocr_block_dto.dart
        │   │   ├── extractors/
        │   │   │   ├── rule_based_field_extractor.dart
        │   │   │   ├── document_type_detector.dart        # QR → receipt; иначе ключевые слова
        │   │   │   ├── fiscal_qr_parser_impl.dart         # t=&s=&fn=&i=&fp=&n=
        │   │   │   └── rules/
        │   │   │       ├── field_rule.dart
        │   │   │       ├── date_rule.dart
        │   │   │       ├── total_rule.dart
        │   │   │       ├── vat_rule.dart
        │   │   │       ├── merchant_rule.dart
        │   │   │       ├── currency_rule.dart
        │   │   │       ├── invoice_number_rule.dart
        │   │   │       └── inn_rule.dart
        │   │   └── repositories/
        │   │       └── recognition_repository_impl.dart
        │   │           # 1) barcode → FiscalData
        │   │           # 2) OCR (или текст PDF)
        │   │           # 3) extract rules (QR-поля не перезаписываются)
        │   │           # 4) suggest category по merchant/ИНН
        │   └── presentation/
        │       ├── providers/
        │       │   ├── ocr_local_datasource_provider.dart
        │       │   ├── barcode_local_datasource_provider.dart
        │       │   ├── field_extractor_provider.dart
        │       │   └── recognition_repository_provider.dart
        │       ├── review/
        │       │   ├── review_screen.dart       # SMART: дубль → диалог; сохранить → /documents/:id
        │       │   ├── review_view.dart         # DUMB: поля + категория + бейдж «из QR»
        │       │   ├── review_controller.dart
        │       │   └── review_state.dart
        │       └── widgets/
        │           ├── t_page_with_highlight.dart
        │           ├── t_editable_field_tile.dart
        │           ├── t_document_type_toggle.dart
        │           ├── t_category_picker.dart        # TCategoryPicker
        │           └── t_fiscal_badge.dart           # TFiscalBadge — «Данные из QR-кода»
        │
        ├── backup/                              # ZIP экспорт / восстановление
        │   ├── domain/
        │   │   ├── entities/
        │   │   │   ├── backup_manifest.dart     # schemaVersion, createdAt, documentCount
        │   │   │   └── backup_info.dart         # lastBackupAt (из SharedPreferences)
        │   │   └── repositories/
        │   │       └── backup_repository.dart   # exportZip / restoreZip / lastBackupAt
        │   ├── data/
        │   │   ├── datasources/
        │   │   │   ├── backup_archive_local_datasource.dart  # archive: ZIP + manifest.json
        │   │   │   └── backup_picker_local_datasource.dart   # file_picker (SAF)
        │   │   ├── dto/
        │   │   │   └── backup_manifest_dto.dart
        │   │   └── repositories/
        │   │       └── backup_repository_impl.dart
        │   └── presentation/
        │       ├── providers/
        │       │   └── backup_repository_provider.dart
        │       └── backup/
        │           ├── backup_screen.dart       # SMART
        │           ├── backup_view.dart         # DUMB: дата последнего бэкапа, кнопки
        │           ├── backup_controller.dart
        │           └── backup_state.dart
        │
        └── settings/
            ├── domain/
            │   ├── entities/app_settings.dart   # defaultCurrency, themeMode
            │   └── repositories/settings_repository.dart
            ├── data/
            │   ├── datasources/settings_local_datasource.dart
            │   ├── dto/app_settings_dto.dart
            │   └── repositories/settings_repository_impl.dart
            └── presentation/
                ├── providers/settings_repository_provider.dart
                ├── settings/
                │   ├── settings_screen.dart     # SMART: валюта, тема, категории, бэкап, удалить всё
                │   ├── settings_view.dart
                │   ├── settings_controller.dart
                │   └── settings_state.dart
                ├── categories/
                │   ├── categories_screen.dart   # SMART: список, добавить, скрыть встроенные
                │   ├── categories_view.dart
                │   ├── categories_controller.dart
                │   └── categories_state.dart
                ├── privacy/
                │   ├── privacy_screen.dart
                │   └── privacy_view.dart
                └── widgets/

assets/
├── images/onboarding/
├── seed/
│   └── merchant_category_seed.json  # стартовый словарь крупных сетей
└── tessdata/                        # только если выбран Tesseract

test/
├── features/
│   ├── recognition/data/extractors/ # правила + fiscal_qr_parser (табличные)
│   ├── documents/data/
│   ├── backup/data/                 # round-trip ZIP на временной БД
│   └── …/presentation/
├── utils/database/
└── fixtures/
    ├── ocr/
    ├── qr/                          # сырые строки t=…&s=… и ожидаемый FiscalData
    └── backup/

integration_test/
├── scan_to_csv_test.dart
└── backup_restore_test.dart
```

**Layouts:**

| Где | Файлы / классы | Назначение |
| --- | --- | --- |
| `shared/layouts/` | `MaxWidthBox`, `TwoPane` | ограничение ширины и master–detail на tablet |

На tablet `DocumentsShellScreen` собирает `ArchiveView` и `DocumentDetailView` через `TwoPane`. На phone карточка — отдельный маршрут `/documents/:id`.

**Назначение `src/utils/`:**

| Папка | Содержимое |
| --- | --- |
| `exceptions/` | sealed `Failure` |
| `constants/` | цвета, размеры, breakpoints, ключи, `default_categories.dart` |
| `database/` | Drift: документы, поля, категории, словарь merchant→category, FTS5, миграции |
| `formatters/` | деньги, даты, нормализация merchant |
| `helpers/` | вспомогательные функции |
| `logging/` | только локально |
| `theme/` | `TAppTheme` + `widget_themes/` |
| `validators/` | валидаторы полей |
| `router/` | go_router, redirect, SMART shell |
| `providers/` | breakpoint, router, БД, SharedPreferences, баннер ошибки |

**Правило именования** — как в E-Chat: `*_screen` / `*_view` / `*_controller` / `*_state`, `t_*.dart` → класс `T…`, `*_repository` / `*_repository_impl`, `*_local_datasource`, `*_dto`.

**Не создавать** папки `mobile/` / `tablet/` с копиями фич.

---

## 6. Domain: ключевые модели

```dart
// features/documents/domain/entities/extracted_field.dart
@freezed
abstract class ExtractedField with _$ExtractedField {
  const ExtractedField._();

  const factory ExtractedField({
    required FieldKind kind,
    required String autoValue,
    required Option<String> userValue,
    required double confidence,
    required String source,             // 'fiscal_qr' | имя правила | 'user'
    required Option<FieldBox> box,
  }) = _ExtractedField;

  String get value => userValue.getOrElse(() => autoValue);
  bool get isEdited => userValue.isSome();
  bool get fromQr => source == 'fiscal_qr';
  bool get needsReview => !isEdited && !fromQr && confidence < 0.6;
}
```

```dart
// features/documents/domain/entities/document.dart
@freezed
abstract class Document with _$Document {
  const factory Document({
    required String id,
    required DocumentType type,
    required DocumentStatus status,
    required List<DocumentPage> pages,
    required List<ExtractedField> fields,
    required Option<String> categoryId,
    required Option<FiscalIdentity> fiscalIdentity,
    required Option<String> recognizedText,
    required DateTime createdAt,
  }) = _Document;
}
```

```dart
// features/recognition/domain/entities/fiscal_data.dart
@freezed
abstract class FiscalData with _$FiscalData {
  const factory FiscalData({
    required DateTime dateTime,
    required String total,              # строка с копейками, как в QR
    required FiscalIdentity identity,
    required SettlementType settlement,
  }) = _FiscalData;
}

@freezed
abstract class FiscalIdentity with _$FiscalIdentity {
  const factory FiscalIdentity({
    required String fn,
    required String fd,
    required String fp,
  }) = _FiscalIdentity;
}
```

```dart
// features/documents/domain/entities/category.dart
@freezed
abstract class Category with _$Category {
  const factory Category({
    required String id,
    required String name,
    required String iconKey,
    required int colorArgb,
    required bool isBuiltin,
    @Default(false) bool isHidden,
  }) = _Category;
}
```

`autoValue` и `userValue` хранятся раздельно — метрика правок и будущий датасет для ML. Поля с `source == 'fiscal_qr'` не перезаписываются OCR-правилами.

---

## 7. Репозитории и сервисы

```dart
// features/documents/domain/repositories/document_repository.dart
abstract class DocumentRepository {
  Stream<Either<Failure, List<Document>>> watchAll(DocumentFilter filter);
  Future<Either<Failure, Document>> getById(String id);
  Future<Either<Failure, Option<Document>>> findByFiscalIdentity(FiscalIdentity id);
  Future<Either<Failure, Document>> createDraft(List<String> tempImagePaths);
  Future<Either<Failure, Document>> saveRecognition({
    required String id,
    required DocumentType type,
    required Option<String> categoryId,
    required Option<FiscalIdentity> fiscalIdentity,
    required String recognizedText,
    required List<ExtractedField> fields,
  });
  Future<Either<Failure, Unit>> updateField(String id, ExtractedField field);
  Future<Either<Failure, Unit>> updateCategory(String id, Option<String> categoryId);
  Future<Either<Failure, Unit>> delete(String id);
  Future<Either<Failure, Unit>> deleteAll();
}
```

```dart
// features/documents/domain/repositories/category_repository.dart
abstract class CategoryRepository {
  Stream<Either<Failure, List<Category>>> watchAll({bool includeHidden = false});
  Future<Either<Failure, Category>> upsert(Category category);
  Future<Either<Failure, Unit>> setHidden(String id, bool hidden);
  Future<Either<Failure, Option<String>>> suggestForMerchant({
    required String merchant,
    Option<String> inn,
  });
  Future<Either<Failure, Unit>> remember({
    required String merchant,
    Option<String> inn,
    required String categoryId,
  });
}
```

```dart
// features/scanner/domain/repositories/scanner_repository.dart
abstract class ScannerRepository {
  /// None — пользователь отменил; это не ошибка.
  Future<Either<Failure, Option<ScannedPages>>> scan(ScanSource source);

  /// Файлы из share-intent (изображения и PDF).
  Future<Either<Failure, ScannedPages>> importShared(SharedPayload payload);
}
```

```dart
// features/backup/domain/repositories/backup_repository.dart
abstract class BackupRepository {
  Future<Either<Failure, Unit>> exportZip();
  Future<Either<Failure, Unit>> restoreZip();
  Future<Either<Failure, Option<DateTime>>> lastBackupAt();
}
```

```dart
// features/recognition/domain/services/field_extractor.dart
abstract interface class FieldExtractor {
  List<ExtractedField> extract({
    required OcrResult ocr,
    required DocumentType type,
    Option<FiscalData> fiscal,
  });
}

// features/recognition/domain/services/fiscal_qr_parser.dart
abstract interface class FiscalQrParser {
  Option<FiscalData> parse(String raw);
}
```

`FieldExtractor` при наличии `fiscal` сразу кладёт `date` и `total` с `source: 'fiscal_qr'` и `confidence: 1.0`; OCR-правила эти kind'ы пропускают.

### Композиция распознавания (TaskEither.Do)

```dart
@override
Future<Either<Failure, RecognitionResult>> recognize(Document document) {
  return TaskEither<Failure, RecognitionResult>.Do(($) async {
    final paths = document.pages.map((p) => p.imagePath).toList();

    final barcodes = await $(
      TaskEither.tryCatch(
        () => _barcode.scan(paths),
        (e, _) => Failure.ocr(e.toString()),
      ),
    );
    final fiscal = barcodes
        .map(_qrParser.parse)
        .where((o) => o.isSome())
        .firstOption
        .flatMap((o) => o);

    // Если документ уже есть по ФН+ФД+ФП — вызывающий покажет диалог.
    // Здесь только собираем результат.

    final ocr = await $(
      TaskEither.tryCatch(
        () => _ocr.recognize(paths),
        (e, _) => Failure.ocr(e.toString()),
      ),
    );

    final detectedType = fiscal.isSome()
        ? const Option.of(DocumentType.receipt)
        : _typeDetector.detect(ocr);
    final type = detectedType.getOrElse(() => document.type);

    final fields = _extractor.extract(ocr: ocr, type: type, fiscal: fiscal);

    final merchant = fields
        .where((f) => f.kind == FieldKind.merchant)
        .map((f) => f.value)
        .firstOption;
    final inn = fields
        .where((f) => f.kind == FieldKind.inn)
        .map((f) => f.value)
        .firstOption;

    final categoryId = await $(
      TaskEither(() => _categories.suggestForMerchant(
            merchant: merchant.getOrElse(() => ''),
            inn: inn,
          )),
    );

    return RecognitionResult(
      ocr: ocr,
      fiscal: fiscal,
      detectedType: detectedType,
      fields: fields,
      suggestedCategoryId: categoryId,
    );
  }).run();
}
```

### Провайдеры

```dart
@Riverpod(keepAlive: true)
OcrLocalDataSource ocrLocalDataSource(Ref ref) {
  final source = MlKitOcrLocalDataSource();
  ref.onDispose(source.close);
  return source;
}

@Riverpod(keepAlive: true)
RecognitionRepository recognitionRepository(Ref ref) {
  return RecognitionRepositoryImpl(
    ocr: ref.watch(ocrLocalDataSourceProvider),
    barcode: ref.watch(barcodeLocalDataSourceProvider),
    qrParser: const FiscalQrParserImpl(),
    extractor: ref.watch(fieldExtractorProvider),
    typeDetector: const DocumentTypeDetector(),
    categories: ref.watch(categoryRepositoryProvider),
  );
}
```

Смена OCR-движка — одна строка в `ocr_local_datasource_provider.dart`.

---

## 8. Ошибки

```dart
@freezed
sealed class Failure with _$Failure {
  const Failure._();

  const factory Failure.scannerUnavailable() = ScannerUnavailableFailure;
  const factory Failure.ocr(String details) = OcrFailure;
  const factory Failure.noTextFound() = NoTextFoundFailure;
  const factory Failure.duplicateDocument(String existingId) = DuplicateDocumentFailure;
  const factory Failure.unsupportedFile(String mime) = UnsupportedFileFailure;
  const factory Failure.storage(String details) = StorageFailure;
  const factory Failure.database(String details) = DatabaseFailure;
  const factory Failure.export(ExportFormat format) = ExportFailure;
  const factory Failure.backup(String details) = BackupFailure;
  const factory Failure.backupVersionUnsupported(int version) = BackupVersionUnsupportedFailure;
  const factory Failure.notFound() = NotFoundFailure;
  const factory Failure.unexpected(Object error) = UnexpectedFailure;

  String get displayMessage => switch (this) {
        ScannerUnavailableFailure() =>
          'Сканер недоступен. Обновите сервисы Google Play или импортируйте фото',
        OcrFailure() => 'Не удалось распознать текст',
        NoTextFoundFailure() =>
          'Текст не найден. Попробуйте переснять при лучшем освещении',
        DuplicateDocumentFailure() => 'Этот чек уже сохранён',
        UnsupportedFileFailure() => 'Этот формат файла не поддерживается',
        StorageFailure() => 'Недостаточно места или нет доступа к файлам',
        DatabaseFailure() => 'Ошибка сохранения',
        ExportFailure(:final format) =>
          'Не удалось экспортировать ${format.name.toUpperCase()}',
        BackupFailure() => 'Не удалось создать или восстановить бэкап',
        BackupVersionUnsupportedFailure() =>
          'Бэкап создан более новой версией приложения',
        NotFoundFailure() => 'Документ не найден',
        UnexpectedFailure() => 'Что-то пошло не так',
      };
}
```

Отмена сканирования — `None`, не `Failure`. Дубль по фискальным номерам — `DuplicateDocumentFailure` с `existingId` для навигации.

---

## 9. Поток данных

**Сканирование и распознавание:**

```
ArchiveView.onScanPressed
    → push('/scan?source=camera')
        → ScannerRepository.scan() → ML Kit Document Scanner
        ← Option<ScannedPages>
        → DocumentRepository.createDraft()
        → pushReplacement('/review/:id')
    → RecognitionRepository.recognize()
        → BarcodeLocalDataSource → FiscalQrParser
        → DocumentRepository.findByFiscalIdentity()   # дубль?
        → OcrLocalDataSource (или текст PDF)
        → FieldExtractor (QR-поля с confidence 1.0)
        → CategoryRepository.suggestForMerchant()
    → правки полей / категории → CategoryRepository.remember()
    → DocumentRepository.saveRecognition()
    → go('/documents/:id')
```

**«Поделиться»:**

```
Другое приложение → ACTION_SEND / SEND_MULTIPLE
    → ShareIntentLocalDataSource (cold/warm)
    → push('/scan?source=share', extra: SharedPayload)
        → ScannerRepository.importShared()
            → PDF? PdfImportLocalDataSource (страницы + текст)
            → иначе пути изображений
        → createDraft → /review/:id  (тот же поток)
```

**Бэкап:**

```
BackupView.onExport
    → BackupRepository.exportZip()
        → копия БД + images/ + manifest.json → ZIP
        → BackupPickerLocalDataSource.save()   # SAF
        → SharedPreferences.lastBackupAt = now

BackupView.onRestore
    → подтверждение «заменить все данные?»
    → BackupRepository.restoreZip()
        → выбрать ZIP → проверить schemaVersion → миграции → заменить БД и файлы
```

**Архив:**

```
ArchiveView.onQueryChanged / onFilterChanged
    → ArchiveController.setFilter()            # debounce 300 мс
        → DocumentRepository.watchAll(filter)  # Drift + FTS5 + categoryId
```

---

## 10. Зависимости (pubspec)

| Пакет | Где используется |
| --- | --- |
| `flutter_riverpod`, `riverpod_annotation` | presentation, providers |
| `freezed_annotation`, `json_annotation` | domain, data |
| `fpdart` | domain, data, controllers |
| `go_router` | `utils/router`, smart-экраны |
| `drift`, `sqlite3_flutter_libs` | `utils/database`, datasources |
| `google_mlkit_document_scanner` | `document_scanner_local_datasource` |
| `google_mlkit_text_recognition` | `mlkit_ocr_local_datasource` (или Tesseract) |
| `google_mlkit_barcode_scanning` | `barcode_local_datasource` |
| `image_picker` | `image_picker_local_datasource` |
| `receive_sharing_intent` | `share_intent_local_datasource` |
| `pdfrx` | `pdf_import_local_datasource` |
| `path_provider`, `path` | файлы документов и бэкапа |
| `pdf` | экспорт PDF |
| `share_plus` | шаринг PDF/CSV |
| `archive` | ZIP бэкапа |
| `file_picker` | выбор места бэкапа / файла восстановления (SAF) |
| `shared_preferences` | onboarding, settings, lastBackupAt |
| `uuid` | id документов и категорий |

`dev_dependencies`: `build_runner`, `riverpod_generator`, `freezed`, `json_serializable`, `drift_dev`, `riverpod_lint`, `custom_lint`, `mocktail`.

Пакеты с нативным кодом (ML Kit, sqlite3, pdfrx, Tesseract) проверить на 16 KB page size до фиксации версий.

---

## 11. Правила (кратко)

### DO

- `@riverpod` / `@Riverpod(keepAlive: true)` для всех провайдеров; репозитории и БД — keepAlive.
- Freezed для entity, Failure, DTO, UI state.
- Репозитории возвращают `Either<Failure, T>`; 2+ шага — `TaskEither.Do`.
- `Option` для «нет значения» (`userValue`, `box`, `fiscal`, отмена сканирования).
- Поля из QR — `source: 'fiscal_qr'`, `confidence: 1.0`; OCR их не перезаписывает.
- Уникальный индекс БД по `(fn, fd, fp)` для дедупликации чеков.
- Правила извлечения и парсер QR — чистый Dart с табличными тестами.
- Изображения только в `getApplicationDocumentsDirectory()`; при удалении — чистить файлы.
- Бэкап через Storage Access Framework (`file_picker`), без `READ_MEDIA_*`.
- Импорт извне — Photo Picker или share intent; без разрешений на хранилище.
- Тяжёлая обработка (OCR, QR, PDF, ZIP) — вне UI-потока.

### DON'T

- ML Kit, Drift, `File`, `share_plus`, `archive` в `presentation/`.
- Импорт `recognition` / `scanner` / `backup` / `settings` из `documents`.
- `READ_MEDIA_IMAGES` / `READ_EXTERNAL_STORAGE`.
- Сетевые вызовы и аналитика без явного решения и обновления Data Safety.
- Затирать `autoValue` правкой пользователя.
- Перезаписывать QR-поля OCR-правилами.
- Прятать бэкап и экспорт CSV за paywall (урок VulpesX — см. competitors.md).
- Отдельные controller'ы или копии экранов «для tablet».
