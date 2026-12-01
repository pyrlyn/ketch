<h1><picture><source media="(prefers-color-scheme: dark)" srcset="../../brand/logo-dark.svg"><img src="../../brand/logo.svg" width="32" height="32" alt="" align="absmiddle"></picture> ketch</h1>

Переклад [англійського README](../../README.md). Джерело істини — англійський текст.

Встановлює будь-який CLI-інструмент або програму прямо з релізів GitHub — без формул, з перевіркою опублікованої контрольної суми, з версіями та чистим вилученням.

Це реалізація ketch на Kotlin. Раніше дерево на Rust живе в [pyrlyn-archive/ketch](https://github.com/pyrlyn-archive/ketch).

- **`ketch`** — командний рядок, зібраний із Kotlin/Native для macOS (arm64), Linux (x86_64, arm64) і Windows (x64).
- **Ketch desktop** — одна програма на Compose Multiplatform для macOS, Windows і Linux: Liquid Glass на macOS, вигляд Windows 11 на Windows, темний вигляд у стилі Adwaita на Linux. Вона запускає нативний `ketch` і спілкується з ним за протоколом JSON-lines.

Статус: ранній порт. Що вже перенесено, видно в [plan/README.md](../../plan/README.md).

Інші переклади: [English](../../README.md), [Русский](../ru/README.md).

## Швидкий старт

Версії інструментів закріплено в [`mise.toml`](../../mise.toml). Встановіть [mise](https://mise.jdx.dev/), потім:

```bash
mise install                 # JDK 21, Gradle, Conan
mise run build               # компіляція, тести, ktlint, detekt
```

Збірці також потрібні спільні пакети в `packages/` робочої області ([подробиці](building.md)). Після успішної збірки:

```bash
./ketch/build/bin/macosArm64/debugExecutable/ketch.kexe --version
mise run desktop             # програма Compose
```

Шлях до двійкового файла вище — налагоджуваний виконуваний файл Kotlin/Native на macOS arm64. Шляхи для Linux і Windows та пакування описано в [Збірці](building.md).

## Приклад

```bash
ketch install owner/repo     # встановити з релізів репозиторію GitHub
ketch list                   # встановлені й доступні пакети
ketch upgrade                # кожен незакріплений пакет до його останнього релізу
ketch uninstall repo         # вилучити знову
```

`ketch --help` і `ketch <command> --help` перелічують усі параметри. До набору команд також входять `update`, `outdated`, `info`, `search`, `pin`, `rollback`, `doctor`, `self` та інші.

## Документація

- [Збірка](building.md): інструментарій, встановлення й задачі mise, спільні збірки, Gradle і пакування, тести.
- [Архітектура](../architecture.md): модулі й те, як вони пов'язані (англійською).
- [Участь](contributing.md): правила змін.
- Наскрізні знімки екрана стільниці: `mise run e2e` (див. [Збірку](building.md)).

## Релізи

У версії одне джерело: `VERSION` у `ketch-core/src/commonMain/kotlin/ketch/core/Version.kt`.
Підніміть її через PR, потім запустіть workflow `release` на `main` з вимкненим `dry-run`. Він тестує,
лінкуює й smoke-перевіряє двійкові файли для macOS arm64, Linux x64 і Windows x64 і створює чернетку попереднього релізу
`v<VERSION>` на цьому коміті main з архівами, їхніми файлами `.sha256` і `SHA256SUMS`;
публікація чернетки створює тег. Він відмовляється від версії, тег якої вже існує. Конвеєр
(`.github/workflows/ci.yml`, перевірка `pipeline / gate`) спочатку збирає й тестує Linux, потім macOS і
Windows паралельно, на кожному push, pull request і ручному запуску.

## Ліцензія

У цьому репозиторії немає файла ліцензії. У метаданих пакета стільниці зазначено
`GPL-3.0-or-later OR royalty-free OR commercial licence`.
