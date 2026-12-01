# Сборка

Перевод [английской страницы Building](../building.md). Источник истины — английский текст.

Версии инструментов закреплены в [`mise.toml`](../../mise.toml) в корне репозитория. Установите
[mise](https://mise.jdx.dev/), затем выполните здесь `mise install`: так появляются JDK 21 (Temurin),
Gradle и Conan. Те же задачи Gradle остаются доступны через `./gradlew`, когда эти инструменты
есть в `PATH`.

В Windows mise по умолчанию запускает задачи через `cmd /c`, который не может запустить `./gradlew` или shell-скрипты в `scripts/ci`. Используйте `mise run --shell 'bash -c' <task>` (Git bash). CI всегда передаёт этот флаг.


Сборке также нужны шесть общих сборок в `packages/` рабочей области (`../../packages/` от
основного checkout): `shared-settings` даёт общие настройки Kotlin/Native, ktlint, detekt и
необязательный удалённый кэш сборки; `pyrlyn-kit` даёт библиотеки TOML, YAML, semver, HTTP и SQLite;
`pyrlyn-snapshot` даёт snapshot-проверки, которые используют тесты; `pyrlyn-glass`, `pyrlyn-fluent` и
`pyrlyn-adwaita` дают компоненты видов приложения рабочего стола для macOS, Windows и Linux. Каждый каталог выше сборки просматривается в поисках
`packages/`, поэтому вложенное worktree тоже их находит; задайте `SHARED_SETTINGS_DIR`, `KOTLIN_KIT_DIR`,
`KOTLIN_SNAPSHOT_DIR`, `KOTLIN_GLASS_DIR`, `KOTLIN_FLUENT_DIR` или `KOTLIN_ADWAITA_DIR`, если они лежат
в другом месте.

```bash
mise install
mise run build
./ketch/build/bin/macosArm64/debugExecutable/ketch.kexe --version
mise run desktop
mise run package-dmg
```

`-Pdiffuser.allTargets=true` добавляет цели Linux. `mise run release` линкует поставляемый
release-двоичный файл. `package-dmg` (или `package-deb`, `package-msi` на этих машинах) собирает приложение рабочего стола
с release-сборкой `ketch` внутри; `mise run desktop` использует ту же, а `:desktop:hotRun` — отладочную,
если `KETCH_EXE` не указывает другую.

Отладочный исполняемый файл Kotlin/Native лежит в `ketch/build/bin/<target>/debugExecutable/ketch.kexe`
(или `ketch.exe` на Windows), где `<target>` — это `macosArm64`, `linuxX64`, `linuxArm64` или `mingwX64`.

## Задачи mise

| Задача | Что запускает |
| --- | --- |
| `mise install` | Устанавливает версии из `mise.toml` (JDK, Gradle, Conan). |
| `mise run build` | `./gradlew build`: компиляция, тесты, ktlint, detekt. |
| `mise run test` | `./gradlew test`: модульные тесты для целей этой машины. |
| `mise run desktop` | `./gradlew :desktop:run`. |
| `mise run package-dmg` / `package-deb` / `package-msi` | Пакет приложения рабочего стола с release-сборкой `ketch` внутри. |
| `mise run release` | `./gradlew :ketch:linkReleaseExecutableMacosArm64`: поставляемый release-двоичный файл с полной оптимизацией всей программы. |
| `mise run release-fast` | Та же линковка из кэша release-двоичных файлов Kotlin/Native; только для разработки и CI, не для поставки. |
| `mise run lint` | `./gradlew ktlintCheck detekt` |
| `mise run format` | `./gradlew ktlintFormat` |
| `mise run e2e` | `./gradlew :desktop:e2e` |
| `mise run e2e-linux` | `desktop/e2e/linux/run.sh`: те же тесты в образе Docker на Colima. |
| `mise run e2e-windows` | `desktop/e2e/windows/run.sh`: те же тесты в виртуальной машине Parallels Windows. |
| `mise run ci-linux` / `ci-macos` / `ci-windows` | Команды Gradle платформенного CI (тесты и release-линковка). |
| `mise run konan-bootstrap -- <tasks>` | Прогревает инструментарий Kotlin/Native. |
| `mise run smoke -- <target> [exe]` | Проверяет, что release CLI сообщает версию проекта. |

## Тесты

```bash
mise run build                 # всё: компиляция, тесты, ktlint, detekt
mise run test                  # модульные тесты для целей этой машины
mise run e2e                   # приложение рабочего стола, настоящий ketch, сравнение снимков
```

Тесты никогда не трогают настоящий `HOME`: сборка направляет `HOME` и `KETCH_HOME` в `build/test-home`
для каждого нативного прогона, и ни один тест не использует сеть.

`:desktop:e2e` отделён от `test`, потому что ему нужен слинкованный `ketch` и он сравнивает экраны
с эталонами, которые действительны только на системе, где их записали (`desktop/e2e/references/<system>/`).
`mise run e2e-linux` запускает те же тесты в образе Docker на Colima, а
`mise run e2e-windows` — в виртуальной машине Parallels Windows. `-Pe2e.record` на любой из трёх систем записывает эталоны
вместо сравнения. Неудачное сравнение оставляет `<screen>_compare.png` и `<screen>_actual.png`
в `desktop/build/e2e`.
