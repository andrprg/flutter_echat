# Ревью: `LocalStorage` + `LocalStorageError` (2026-12-12, pass 2)

Контекст: `lib/src/shared/datasources/local_storage.dart`, `lib/src/utils/exceptions/local_storage_error.dart`  
Предыдущее: `2026-12-12-local-storage-rereview.md`  
Проверка: `dart analyze` на этих файлах.

## Итог

`keyNotFound` дочищен, `var result` убран, публичный `clear()` добавлен, convert логируется. **Файл сейчас не компилируется** из‑за лишней `},` в `_clearCorrupt`. После этой правки останутся в основном medium/low по логам и shadowing.

---

## Прогресс с pass 1

| Пункт | Статус |
| --- | --- |
| Рассинхрон `keyNotFound` / freezed / `toFailure` | **fixed** |
| Лог у `convert` | **fixed** |
| `var result` | **fixed** → прямой `return TaskEither.Do` |
| Публичный `clear` | **добавлен**, но см. critical ниже |

---

## [critical] Синтаксическая ошибка в `_clearCorrupt`

- Где: `local_storage.dart` ~157–159
- Что:

```dart
(e, st) => LocalStorageError.io(error: e).toFailure(),
},  // ← лишняя строка
);
```

- Почему: `dart analyze` → `Expected an identifier` / `Expected to find ')'` (exit 3)
- Рекомендация: убрать `},`, оставить:

```dart
(e, st) => LocalStorageError.io(error: e).toFailure(),
);
```

- Статус: open

## [medium] `StackTrace` не в logger

- Где: `save`, `getString`, `jsonDecode`, `Map.from`, `fromJson` (и при желании clear-путь)
- Что: `(e, st)` — `st` не передаётся в `logger.e(..., stackTrace: st)`
- Статус: open

## [low] Shadowing `_clearThenLeft<T>`

- Где: строка ~134; analyzer: `avoid_shadowing_type_parameters`
- Рекомендация: `_clearThenLeft<R>(...)`
- Статус: open

## [low] Двойной смысл логов clear

- Где: при corruption `_clearThenLeft` логирует сбой remove; сам `_clearCorrupt` при вызове из `clear()` **не** логирует (только `toFailure`)
- Что: поведение ок для best-effort recovery; для публичного `clear()` ошибка уйдёт в `Failure` без локального лога — на усмотрение (либо лог в `clear`/`_clearCorrupt`, либо полагаться на вызывающего)
- Статус: open (дизайн)

## [low] Лог `Map.from` без `error` / `stackTrace`

- Где: ветка приведения к `Map<String, dynamic>`
- Статус: open

## [low] Форматирование / dartdoc `clear`

- Где: `clear()` без отступа как у соседних методов; dartdoc одна строка, без упоминания `Failure` / связи с `_clearCorrupt`
- Статус: open

## [info] `shared/datasources/` вне `directory-structure.mdc`

- Статус: open

---

## Что ок

- Контракт: `save` / `load` (`Option`) / `clear` → `TaskEither<Failure, …>`
- Единый `_clearThenLeft`, best-effort clear не подменяет исходный Failure
- `LocalStorageError` без `keyNotFound`; `toFailure` и freezed согласованы
- `Map<String, dynamic>.from` вместо голого `as`
- Dartdoc слоя у error-типа актуален

## Декомпозиция

Не нужна. Срочно — починить синтаксис `_clearCorrupt`; остальное — косметика логов/имён.
