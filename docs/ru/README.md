<h1><picture><source media="(prefers-color-scheme: dark)" srcset="../../brand/logo-dark.svg"><img src="../../brand/logo.svg" width="32" height="32" alt="" align="absmiddle"></picture> ketch</h1>

Перевод [английского README](../../README.md). Источник истины — английский текст.

Устанавливает любой CLI-инструмент или приложение прямо из релизов GitHub — без формул, с проверкой опубликованной контрольной суммы, с версиями и чистым удалением.

Это реализация ketch на Kotlin. Более раннее дерево на Rust живёт в [pyrlyn-archive/ketch](https://github.com/pyrlyn-archive/ketch).

- **`ketch`** — командная строка, собранная с Kotlin/Native для macOS (arm64), Linux (x86_64, arm64) и Windows (x64).
- **Ketch desktop** — одно приложение на Compose Multiplatform для macOS, Windows и Linux: Liquid Glass на macOS, вид Windows 11 на Windows, тёмный вид в стиле Adwaita на Linux. Оно запускает нативный `ketch` и общается с ним по протоколу JSON-lines.

Статус: ранний порт. Что уже перенесено, видно в [plan/README.md](../../plan/README.md).

Другие переводы: [English](../../README.md), [Українська](../uk/README.md).

## Быстрый старт

Версии инструментов закреплены в [`mise.toml`](../../mise.toml). Установите [mise](https://mise.jdx.dev/), затем:

```bash
mise install                 # JDK 21, Gradle, Conan
mise run build               # компиляция, тесты, ktlint, detekt
```

Сборке также нужны общие пакеты в `packages/` рабочей области ([подробности](building.md)). После успешной сборки:

```bash
./ketch/build/bin/macosArm64/debugExecutable/ketch.kexe --version
mise run desktop             # приложение Compose
```

Путь к двоичному файлу выше — отладочный исполняемый файл Kotlin/Native на macOS arm64. Пути для Linux и Windows и упаковка описаны в [Сборке](building.md).

## Пример

```bash
ketch install owner/repo     # установить из релизов репозитория GitHub
ketch list                   # установленные и доступные пакеты
ketch upgrade                # каждый незакреплённый пакет до его последнего релиза
ketch uninstall repo         # удалить снова
```

`ketch --help` и `ketch <command> --help` перечисляют все параметры. В набор команд также входят `update`, `outdated`, `info`, `search`, `pin`, `rollback`, `doctor`, `self` и другие.

## Документация

- [Сборка](building.md): инструментарий, установка и задачи mise, общие сборки, Gradle и упаковка, тесты.
- [Архитектура](../architecture.md): модули и как они связаны (на английском).
- [Участие](contributing.md): правила изменений.
- Сквозные снимки экрана рабочего стола: `mise run e2e` (см. [Сборку](building.md)).

## Релизы

У версии один источник: `VERSION` в `ketch-core/src/commonMain/kotlin/ketch/core/Version.kt`.
Поднимите её через PR, затем запустите workflow `release` на `main` с выключенным `dry-run`. Он тестирует,
линкует и smoke-проверяет двоичные файлы для macOS arm64, Linux x64 и Windows x64 и создаёт черновик предварительного релиза
`v<VERSION>` на этом коммите main с архивами, их файлами `.sha256` и `SHA256SUMS`;
публикация черновика создаёт тег. Он отказывается от версии, тег которой уже существует. Конвейер
(`.github/workflows/ci.yml`, проверка `pipeline / gate`) сначала собирает и тестирует Linux, затем macOS и
Windows параллельно, при каждом push, pull request и ручном запуске.

## Лицензия

В этом репозитории нет файла лицензии. В метаданных пакета рабочего стола указано
`GPL-3.0-or-later OR royalty-free OR commercial licence`.
