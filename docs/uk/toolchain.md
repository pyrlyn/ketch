# Інструментарій

Переклад [англійського toolchain.md](../../toolchain.md). Джерело істини — англійський текст.

Встановіть [mise](https://mise.jdx.dev/) і виконайте `mise install` у цьому репозиторії. Версії закріплено
в [`mise.toml`](../../mise.toml). Після цього використовуйте `mise run <task>` (див. [Збірку](building.md)) або
`mise exec -- <command>`, щоб команда бачила цей інструментарій.

| Програма | Як встановити | Навіщо тут | Джерело |
| --- | --- | --- | --- |
| JDK 21 (Temurin 21.0.13.1+2.0.LTS) | mise | Запускає Gradle, демон Kotlin і програму стільниці; його jpackage збирає dmg, deb і msi програми | https://adoptium.net |
| Gradle 9.8.2 | mise (як і обгортка, `./gradlew`) | Збірка | https://github.com/gradle/gradle |
| Kotlin 2.4.21 | плагін Gradle | Мова, Kotlin/Native, Kotlin Multiplatform | https://github.com/JetBrains/kotlin |
| shared-settings | `packages/shared-settings` вище збірки (або `SHARED_SETTINGS_DIR`), локальна included-збірка | Спільні цілі, розмір релізу, ktlint, detekt, налаштування | `packages/shared-settings` (без віддаленого) |
| pyrlyn-kit | `packages/pyrlyn-kit` вище збірки (або `KOTLIN_KIT_DIR`), локальна included-збірка | Бібліотеки файлів, TOML, YAML, semver, HTTP, SQLite і дочірніх процесів, спільні з rtok-kotlin | `packages/pyrlyn-kit` (без віддаленого) |
| pyrlyn-snapshot | `packages/pyrlyn-snapshot` вище збірки (або `KOTLIN_SNAPSHOT_DIR`), локальна included-збірка | snapshot-перевірки у форматі insta | `packages/pyrlyn-snapshot` (без віддаленого) |
| pyrlyn-glass | `packages/pyrlyn-glass` вище збірки (або `KOTLIN_GLASS_DIR`), локальна included-збірка | Компоненти Glass вигляду macOS | `packages/pyrlyn-glass` (https://github.com/pyrlyn/packages) |
| pyrlyn-fluent | `packages/pyrlyn-fluent` вище збірки (або `KOTLIN_FLUENT_DIR`), локальна included-збірка | Компоненти UI Windows 11 вигляду Windows | `packages/pyrlyn-fluent` (https://github.com/pyrlyn/packages) |
| pyrlyn-adwaita | `packages/pyrlyn-adwaita` вище збірки (або `KOTLIN_ADWAITA_DIR`), локальна included-збірка | Компоненти UI в стилі Adwaita вигляду Linux | `packages/pyrlyn-adwaita` (https://github.com/pyrlyn/packages) |
| git | система | Контроль версій | https://git-scm.com |
| conan 2.34.0 | mise (pyrlyn-kit) | Завантажує статичні bzip2 і liblzma, які лінкує `archive` у pyrlyn-kit | https://github.com/conan-io/conan |
| zlib | платформна бібліотека Kotlin/Native (`platform.zlib`), через pyrlyn-kit | gzip і deflate в архівах | https://zlib.net |
| hdiutil, pkgutil, ditto | система macOS | Розпакування релізів `.dmg` і `.pkg` | https://developer.apple.com |
| Docker на Colima | Homebrew | Запускає `:desktop:e2e` на Linux, у `desktop/e2e/linux/Dockerfile` (Temurin 21, Cantarell, Xvfb) | https://github.com/abiosoft/colima |
| Parallels Desktop | інсталятор Parallels | Віртуальна машина Windows 11, у якій `desktop/e2e/windows/run.sh` запускає `:desktop:e2e` | https://www.parallels.com |

## Gradle

| Пакет | Де | Джерело | Навіщо тут |
| --- | --- | --- | --- |
| org.jetbrains.kotlinx:kotlinx-serialization-json 1.12.0 | local | https://github.com/Kotlin/kotlinx.serialization | JSON: `state.json`, GitHub API, протокол стільниці |
| org.jetbrains.kotlinx:kotlinx-io-core 0.9.1 | local | https://github.com/Kotlin/kotlinx-io | Файли й шляхи в спільному коді |
| org.jetbrains.kotlinx:kotlinx-coroutines-core 1.11.0 | local | https://github.com/Kotlin/kotlinx.coroutines | Паралельність, скасування |
| org.jetbrains.kotlinx:kotlinx-coroutines-swing 1.11.0 | local | https://github.com/Kotlin/kotlinx.coroutines | Головний диспетчер програми стільниці |
| org.jetbrains.kotlinx:kotlinx-coroutines-test 1.11.0 | local | https://github.com/Kotlin/kotlinx.coroutines | Тести стільниці |
| net.java.dev.jna:jna 5.19.1 | через pyrlyn-fluent | https://github.com/java-native-access/jna | Виклики Win32 і DWM для рамки Windows 11 |
| org.kotlincrypto.hash:sha2 0.8.0 | local | https://github.com/KotlinCrypto/hash | Потоковий SHA-256 завантажень (Rust: sha2) |
| pyrlyn.kit:fs, toml, toml-aot, yaml-aot, semver, http-ktor, db-room, db-sqldelight, process, archive, cli, icons | local (included-збірка) | `packages/pyrlyn-kit` | Стійкий до збоїв запис файлів (Rust: fs-kit), читання TOML і правка зі збереженням коментарів, читання YAML, версії, HTTP, SQLite і SQLDelight на ньому, хуки з крайнім терміном (Rust: run_with_deadline), tar/zip/gzip/bzip2/xz (Rust: tar, zip, flate2, bzip2, xz2), командний рядок із довідкою й помилками clap, скрипти доповнення й man-сторінки (Rust: clap, clap_complete, clap_mangen), значки рядка статусу (Rust: operation-icons) |
| pyrlyn.glass:glass | local (included-збірка) | `packages/pyrlyn-glass` | Панелі, елементи, аркуш і розкладка вигляду macOS (програма macOS: Liquid Glass у SwiftUI) |
| pyrlyn.fluent:fluent | local (included-збірка) | `packages/pyrlyn-fluent` | Поверхні, елементи, навігація й діалог вигляду Windows (програма Windows: WinUI) |
| pyrlyn.adwaita:adwaita | local (included-збірка) | `packages/pyrlyn-adwaita` | Поверхні, елементи, списки й накладання вигляду Linux |
| pyrlyn.snapshot:snapshot | local (included-збірка, лише тести) | `packages/pyrlyn-snapshot` | Файли `.snap` Rust ketch, що читаються як є (Rust: insta) |
| pyrlyn.kit:loopback | local (included-збірка, лише тести) | `packages/pyrlyn-kit` | Написаний вручну HTTP-сервер на 127.0.0.1 для захистів завантаження (тести Rust: сирий `TcpListener`) |
| io.ktor:ktor-client-core, -darwin, -curl 3.6.0 | через pyrlyn-kit | https://github.com/ktorio/ktor | HTTP-клієнт (Rust: ureq) |
| androidx.sqlite:sqlite-bundled 2.7.1 | через pyrlyn-kit | https://developer.android.com/jetpack/androidx/releases/sqlite | SQLite зі вбудованим SQLite (Rust: libsqlite3-sys, bundled) |
| app.cash.sqldelight (плагін Gradle, runtime, sqlite-3-38-dialect) 2.4.1 | local; runtime через pyrlyn-kit | https://github.com/sqldelight/sqldelight | Запити `stats.db`, типізовані й перевірені за схемою на етапі збірки (Rust: diesel) |
| io.kotest:kotest-assertions-core 6.2.6 | local | https://github.com/kotest/kotest | Перевірки в тестах |
| io.github.optimumcode:json-schema-validator 0.5.5 | local | https://github.com/OptimumCode/json-schema-validator | Тести: маніфести й конфігурація проти схем, які публікує Rust ketch (Rust: jsonschema) |
| org.jetbrains.kotlin:kotlin-test | local | https://github.com/JetBrains/kotlin | Тести |
| io.github.takahirom.roborazzi:roborazzi-compose-desktop 1.77.0 | local | https://github.com/takahirom/roborazzi | Тести: порівнює екрани `:desktop:e2e` з еталонами й малює різницю |
| Compose Multiplatform 1.12.2 (`org.jetbrains.compose`) | local | https://github.com/JetBrains/compose-multiplatform | UI стільниці, його рядки (`compose.components.resources`) і UI-тести (`compose.uiTest`) |
| com.mikepenz:multiplatform-markdown-renderer-m3 0.46.0 | local | https://github.com/mikepenz/multiplatform-markdown-renderer | Markdown журналу змін у програмі стільниці (програма macOS: `AttributedString(markdown:)`) |
| org.jlleitschuh.gradle.ktlint 14.2.0 (ktlint 1.8.0) | через shared-settings | https://github.com/JLLeitschuh/ktlint-gradle | Перевірка форматування |
| dev.detekt 2.0.0-alpha.6 | через shared-settings | https://github.com/detekt/detekt | Статичний аналіз |
| com.github.burrunan.s3-build-cache 1.9.10 | local (settings) | https://github.com/burrunan/gradle-s3-build-cache | Необов'язковий віддалений кеш збірки S3/R2; вимкнений без ключів |

## Conan (ConanCenter, через pyrlyn-kit)

| Пакет | Де | Джерело | Навіщо тут |
| --- | --- | --- | --- |
| bzip2 1.0.8 | через pyrlyn-kit (`archive/conan.lock`) | https://sourceware.org/bzip2/ | кодек bzip2, лінкується статично |
| xz_utils 5.8.4 | через pyrlyn-kit (`archive/conan.lock`) | https://github.com/tukaani-project/xz | декодер xz (liblzma), лінкується статично |

## mise

| Пакет | Де | Джерело | Навіщо тут |
| --- | --- | --- | --- |
| java temurin-21.0.13.1+2.0.LTS | mise.toml | https://adoptium.net | JDK |
| gradle 9.8.2 | mise.toml | https://github.com/gradle/gradle | Як в обгортки |
| conan 2.34.0 | mise.toml | https://github.com/conan-io/conan | Завантажує статичні bzip2 і liblzma для pyrlyn-kit |
| libunistring-dev | apt, лише Linux у CI | https://www.gnu.org/software/libunistring/ | Заголовкові файли, щоб тестовий двійковий файл ketch-core міг злінкувати libunistring; в образі runner є лише runtime-бібліотека. У mise немає backend для apt/системних бібліотек, тому це лишається пакетом apt у `.github/workflows/ci.yml`. |
