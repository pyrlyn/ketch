# Инструментарий

Перевод [английского toolchain.md](../../toolchain.md). Источник истины — английский текст.

Установите [mise](https://mise.jdx.dev/) и выполните `mise install` в этом репозитории. Версии закреплены
в [`mise.toml`](../../mise.toml). После этого используйте `mise run <task>` (см. [Сборку](building.md)) или
`mise exec -- <command>`, чтобы команда видела этот инструментарий.

| Программа | Как установить | Зачем здесь | Источник |
| --- | --- | --- | --- |
| JDK 21 (Temurin 21.0.13.1+2.0.LTS) | mise | Запускает Gradle, демон Kotlin и приложение рабочего стола; его jpackage собирает dmg, deb и msi приложения | https://adoptium.net |
| Gradle 9.8.2 | mise (как и обёртка, `./gradlew`) | Сборка | https://github.com/gradle/gradle |
| Kotlin 2.4.21 | плагин Gradle | Язык, Kotlin/Native, Kotlin Multiplatform | https://github.com/JetBrains/kotlin |
| shared-settings | `packages/shared-settings` выше сборки (или `SHARED_SETTINGS_DIR`), локальная included-сборка | Общие цели, размер релиза, ktlint, detekt, настройки | `packages/shared-settings` (без удалённого) |
| pyrlyn-kit | `packages/pyrlyn-kit` выше сборки (или `KOTLIN_KIT_DIR`), локальная included-сборка | Библиотеки файлов, TOML, YAML, semver, HTTP, SQLite и дочерних процессов, общие с rtok-kotlin | `packages/pyrlyn-kit` (без удалённого) |
| pyrlyn-snapshot | `packages/pyrlyn-snapshot` выше сборки (или `KOTLIN_SNAPSHOT_DIR`), локальная included-сборка | snapshot-проверки в формате insta | `packages/pyrlyn-snapshot` (без удалённого) |
| pyrlyn-glass | `packages/pyrlyn-glass` выше сборки (или `KOTLIN_GLASS_DIR`), локальная included-сборка | Компоненты Glass вида macOS | `packages/pyrlyn-glass` (https://github.com/pyrlyn/packages) |
| pyrlyn-fluent | `packages/pyrlyn-fluent` выше сборки (или `KOTLIN_FLUENT_DIR`), локальная included-сборка | Компоненты UI Windows 11 вида Windows | `packages/pyrlyn-fluent` (https://github.com/pyrlyn/packages) |
| pyrlyn-adwaita | `packages/pyrlyn-adwaita` выше сборки (или `KOTLIN_ADWAITA_DIR`), локальная included-сборка | Компоненты UI в стиле Adwaita вида Linux | `packages/pyrlyn-adwaita` (https://github.com/pyrlyn/packages) |
| git | система | Контроль версий | https://git-scm.com |
| conan 2.34.0 | mise (pyrlyn-kit) | Загружает статические bzip2 и liblzma, которые линкует `archive` в pyrlyn-kit | https://github.com/conan-io/conan |
| zlib | платформенная библиотека Kotlin/Native (`platform.zlib`), через pyrlyn-kit | gzip и deflate в архивах | https://zlib.net |
| hdiutil, pkgutil, ditto | система macOS | Распаковка релизов `.dmg` и `.pkg` | https://developer.apple.com |
| Docker на Colima | Homebrew | Запускает `:desktop:e2e` на Linux, в `desktop/e2e/linux/Dockerfile` (Temurin 21, Cantarell, Xvfb) | https://github.com/abiosoft/colima |
| Parallels Desktop | установщик Parallels | Виртуальная машина Windows 11, в которой `desktop/e2e/windows/run.sh` запускает `:desktop:e2e` | https://www.parallels.com |

## Gradle

| Пакет | Где | Источник | Зачем здесь |
| --- | --- | --- | --- |
| org.jetbrains.kotlinx:kotlinx-serialization-json 1.12.0 | local | https://github.com/Kotlin/kotlinx.serialization | JSON: `state.json`, GitHub API, протокол рабочего стола |
| org.jetbrains.kotlinx:kotlinx-io-core 0.9.1 | local | https://github.com/Kotlin/kotlinx-io | Файлы и пути в общем коде |
| org.jetbrains.kotlinx:kotlinx-coroutines-core 1.11.0 | local | https://github.com/Kotlin/kotlinx.coroutines | Параллельность, отмена |
| org.jetbrains.kotlinx:kotlinx-coroutines-swing 1.11.0 | local | https://github.com/Kotlin/kotlinx.coroutines | Главный диспетчер приложения рабочего стола |
| org.jetbrains.kotlinx:kotlinx-coroutines-test 1.11.0 | local | https://github.com/Kotlin/kotlinx.coroutines | Тесты рабочего стола |
| net.java.dev.jna:jna 5.19.1 | через pyrlyn-fluent | https://github.com/java-native-access/jna | Вызовы Win32 и DWM для рамки Windows 11 |
| org.kotlincrypto.hash:sha2 0.8.0 | local | https://github.com/KotlinCrypto/hash | Потоковый SHA-256 загрузок (Rust: sha2) |
| pyrlyn.kit:fs, toml, toml-aot, yaml-aot, semver, http-ktor, db-room, db-sqldelight, process, archive, cli, icons | local (included-сборка) | `packages/pyrlyn-kit` | Устойчивая к сбоям запись файлов (Rust: fs-kit), чтение TOML и правка с сохранением комментариев, чтение YAML, версии, HTTP, SQLite и SQLDelight на нём, хуки с крайним сроком (Rust: run_with_deadline), tar/zip/gzip/bzip2/xz (Rust: tar, zip, flate2, bzip2, xz2), командная строка с справкой и ошибками clap, скрипты дополнения и man-страницы (Rust: clap, clap_complete, clap_mangen), значки строки статуса (Rust: operation-icons) |
| pyrlyn.glass:glass | local (included-сборка) | `packages/pyrlyn-glass` | Панели, элементы, лист и раскладка вида macOS (приложение macOS: Liquid Glass в SwiftUI) |
| pyrlyn.fluent:fluent | local (included-сборка) | `packages/pyrlyn-fluent` | Поверхности, элементы, навигация и диалог вида Windows (приложение Windows: WinUI) |
| pyrlyn.adwaita:adwaita | local (included-сборка) | `packages/pyrlyn-adwaita` | Поверхности, элементы, списки и наложения вида Linux |
| pyrlyn.snapshot:snapshot | local (included-сборка, только тесты) | `packages/pyrlyn-snapshot` | Файлы `.snap` Rust ketch, читаемые как есть (Rust: insta) |
| pyrlyn.kit:loopback | local (included-сборка, только тесты) | `packages/pyrlyn-kit` | Написанный вручную HTTP-сервер на 127.0.0.1 для защит загрузки (тесты Rust: сырой `TcpListener`) |
| io.ktor:ktor-client-core, -darwin, -curl 3.6.0 | через pyrlyn-kit | https://github.com/ktorio/ktor | HTTP-клиент (Rust: ureq) |
| androidx.sqlite:sqlite-bundled 2.7.1 | через pyrlyn-kit | https://developer.android.com/jetpack/androidx/releases/sqlite | SQLite со встроенным SQLite (Rust: libsqlite3-sys, bundled) |
| app.cash.sqldelight (плагин Gradle, runtime, sqlite-3-38-dialect) 2.4.1 | local; runtime через pyrlyn-kit | https://github.com/sqldelight/sqldelight | Запросы `stats.db`, типизированные и проверяемые по схеме на этапе сборки (Rust: diesel) |
| io.kotest:kotest-assertions-core 6.2.6 | local | https://github.com/kotest/kotest | Проверки в тестах |
| io.github.optimumcode:json-schema-validator 0.5.5 | local | https://github.com/OptimumCode/json-schema-validator | Тесты: манифесты и конфигурация против схем, которые публикует Rust ketch (Rust: jsonschema) |
| org.jetbrains.kotlin:kotlin-test | local | https://github.com/JetBrains/kotlin | Тесты |
| io.github.takahirom.roborazzi:roborazzi-compose-desktop 1.77.0 | local | https://github.com/takahirom/roborazzi | Тесты: сравнивает экраны `:desktop:e2e` с эталонами и рисует разницу |
| Compose Multiplatform 1.12.2 (`org.jetbrains.compose`) | local | https://github.com/JetBrains/compose-multiplatform | UI рабочего стола, его строки (`compose.components.resources`) и UI-тесты (`compose.uiTest`) |
| com.mikepenz:multiplatform-markdown-renderer-m3 0.46.0 | local | https://github.com/mikepenz/multiplatform-markdown-renderer | Markdown журнала изменений в приложении рабочего стола (приложение macOS: `AttributedString(markdown:)`) |
| org.jlleitschuh.gradle.ktlint 14.2.0 (ktlint 1.8.0) | через shared-settings | https://github.com/JLLeitschuh/ktlint-gradle | Проверка форматирования |
| dev.detekt 2.0.0-alpha.6 | через shared-settings | https://github.com/detekt/detekt | Статический анализ |
| com.github.burrunan.s3-build-cache 1.9.10 | local (settings) | https://github.com/burrunan/gradle-s3-build-cache | Необязательный удалённый кэш сборки S3/R2; выключен без ключей |

## Conan (ConanCenter, через pyrlyn-kit)

| Пакет | Где | Источник | Зачем здесь |
| --- | --- | --- | --- |
| bzip2 1.0.8 | через pyrlyn-kit (`archive/conan.lock`) | https://sourceware.org/bzip2/ | кодек bzip2, линкуется статически |
| xz_utils 5.8.4 | через pyrlyn-kit (`archive/conan.lock`) | https://github.com/tukaani-project/xz | декодер xz (liblzma), линкуется статически |

## mise

| Пакет | Где | Источник | Зачем здесь |
| --- | --- | --- | --- |
| java temurin-21.0.13.1+2.0.LTS | mise.toml | https://adoptium.net | JDK |
| gradle 9.8.2 | mise.toml | https://github.com/gradle/gradle | Как у обёртки |
| conan 2.34.0 | mise.toml | https://github.com/conan-io/conan | Загружает статические bzip2 и liblzma для pyrlyn-kit |
| libunistring-dev | apt, только Linux в CI | https://www.gnu.org/software/libunistring/ | Заголовочные файлы, чтобы тестовый двоичный файл ketch-core мог слинковать libunistring; в образе runner есть только runtime-библиотека. У mise нет backend для apt/системных библиотек, поэтому это остаётся пакетом apt в `.github/workflows/ci.yml`. |
