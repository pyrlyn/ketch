# AGENTS.md — ketch

Перевод [английского AGENTS.md](../../AGENTS.md). Источник истины — английский текст.

Если выше по дереву есть `AGENTS.md` или `CLAUDE.md`, следуйте и ему; при конфликте спросите создателя.

Другие переводы: [English](../../AGENTS.md), [Українська](../uk/AGENTS.md).

## Что это за проект

Порт [ketch](https://github.com/pyrlyn/ketch) (Rust) на Kotlin: ядро и командная строка `ketch`
на Kotlin/Native и одно приложение Compose Multiplatform (JVM) вместо приложений SwiftUI и WinUI.
ketch устанавливает инструменты командной строки и приложения прямо из релизов GitHub,
с проверкой опубликованной контрольной суммы, с версиями и чистым удалением.

Источник истины для поведения — дерево Rust в `../ketch`. Порт сохраняет командную строку,
её вывод, TOML конфигурации и манифеста, `ketch.lock`, `state.json`, раскладку `~/.ketch` и
`stats.db` взаимозаменяемыми с Rust ketch.

## Где что лежит

| Путь | Что это |
| --- | --- |
| `ketch-core/` | Порт `crates/ketch-core`; пакет `ketch.core.<rust module>` |
| `ketch/` | Исполняемый файл `ketch`; порт `src/` (`cli.rs`, `cmd/`, `ui.rs`, …) |
| `ketch-wire/` | Записи и протокол JSON-lines между `ketch serve` и приложением рабочего стола (порт поверхности `crates/ketch-ffi`); собирается для native и jvm |
| `desktop/` | Приложение Compose (JVM); запускает нативный `ketch`. Glass на macOS (`ui/glass/`), Fluent на Windows (`ui/fluent/`), Adwaita на Linux (`ui/adwaita/`), Material 3 в остальных случаях (`ui/screens/`) |
| `desktop/e2e/` | Данные сквозных тестов, эталонные снимки каждой системы и запуски Linux и Windows; сами тесты в `desktop/src/test/kotlin/ketch/desktop/e2e/` |
| `buildSrc/` | Convention-плагины `ketch.kmp` и `ketch.compose` |
| `plan/` | Задачи, по папке на задачу; `plan/README.md` содержит карту порта и решения |

## Дизайн

Платформенные виды приложения рабочего стола спроектированы в Figma.

### Windows (Fluent)

Вид Windows спроектирован в Figma:
[ketch Store — Windows 11](https://www.figma.com/design/gZ6nDsVkPPKjGlZSdbEPdq).

| Страница | Что это |
| --- | --- |
| [Foundations](https://www.figma.com/design/gZ6nDsVkPPKjGlZSdbEPdq?node-id=2-2) | Переменные `Color` (режимы Light / Dark) и `Size`, текстовые стили, стили эффектов (Acrylic window, flyout, card glass) |
| [UI Kit](https://www.figma.com/design/gZ6nDsVkPPKjGlZSdbEPdq?node-id=2-3) | Библиотека компонентов Ketch Windows 11: иконки, Button, StatusBadge, TextBox, ToggleSwitch, NavigationItem, TitleBar, AppIcon, ListItem, SettingsCard, AppTile, ContentDialog и другие |
| [Screens](https://www.figma.com/design/gZ6nDsVkPPKjGlZSdbEPdq?node-id=2-4) | Каждый экран приложения, собранный только из экземпляров UI Kit, плюс копия Discover в тёмном режиме |

Когда вы работаете над видом Windows (`desktop/…/ui/fluent/`):

- Сначала прочитайте экран в Figma (Figma MCP `get_design_context` / `get_screenshot` на фрейме)
  и собирайте его из соответствующего компонента `pyrlyn-fluent`; описание компонента UI Kit
  говорит, для чего он.
- Цвета, отступы и радиусы в коде берутся из `desktop/design/tokens.json`. У каждой переменной Figma
  CSS-имя указано как code syntax (`var(--accent)`); если они расходятся, побеждает `tokens.json`,
  а исправлять нужно переменную в Figma.
- Новые экраны или компоненты в Figma собираются из экземпляров UI Kit и привязываются к его переменным
  и стилям, никогда из сырых цветов или отвязанных копий. Сначала добавьте недостающий элемент в UI Kit,
  затем используйте его.
- В Figma используется Open Sans, потому что Segoe UI Variable там недоступен; приложение использует
  системный Segoe UI Variable.

### Linux (Adwaita)

Вид Linux (`desktop/.../ui/adwaita/`, компоненты из pyrlyn-adwaita) следует дизайну
**Ketch Linux**, стилю матового стекла GNOME/libadwaita.

- Figma: <https://www.figma.com/design/kjFRSE8wBULXeegP5pl7bf>
  - Страница **UI Kit**: переменные (`Ketch Linux · Color`, `Ketch Linux · Size`), текстовые и эффектные
    стили, 37 иконок и 29 компонентов с вариантами и свойствами (Button, StatusPill, Switch,
    ActionRow, HeaderBar, Dialog, FormField, …).
  - Страница **Screens**: 13 фреймов рабочего стола из экземпляров набора. Discover, Installed, Updates,
    Activity, Main menu, Package detail, Doctor, Settings, Uninstall dialog, Sign in, Create
    account, Profile, Account settings.
- Дизайн-система с токенами, спецификациями компонентов и заметками по использованию:
  <https://claude.ai/artifact/48tdpYBEYVGL7pYjbGSjrw>
- Интерактивный холст тех же экранов: <https://claude.ai/artifact/QyfBhRwhfGjJAFFKotsaKw>

Правила для агентов:

- Прочитайте файл Figma (Figma MCP: `get_design_context`, `get_screenshot`,
  `get_variable_defs`) прежде чем собирать или менять экран Linux.
- Сопоставляйте переменные Figma с токенами темы. Не зашивайте цвета, радиусы или отступы.
- Когда экрану нужно то, чего нет в наборе, добавьте это на страницу UI Kit как компонент, затем
  поставьте его экземпляр на экран.
- Держите стиль плоским: иконки, значки статуса и плитки дока используют сплошной цвет плюс тень 1–2 px.
  Глубина есть только у обоев и стекла окна.
- Используйте приёмы GNOME: панель заголовка с переключателем видов, гамбургер главного меню, списки в рамке и
  переключатели GNOME. Не делайте это похожим на Windows или iOS.

## Сборка и тесты

Установите [mise](https://mise.jdx.dev/), затем выполните `mise install` в этом репозитории (версии
закреплены в `mise.toml`). Так появляются JDK 21, Gradle и Conan. Общие сборки Kotlin
(`shared-settings`, `pyrlyn-kit`, `pyrlyn-snapshot`, `pyrlyn-glass`, `pyrlyn-fluent` и
`pyrlyn-adwaita`) по-прежнему берутся из `packages/`, находимых в любом каталоге-предке (или
`SHARED_SETTINGS_DIR`, `KOTLIN_KIT_DIR`, `KOTLIN_SNAPSHOT_DIR`, `KOTLIN_GLASS_DIR`,
`KOTLIN_FLUENT_DIR`, `KOTLIN_ADWAITA_DIR`). Файлы, TOML, YAML, semver, HTTP и SQLite приходят из
pyrlyn-kit: меняйте их там, а не здесь. Компоненты Glass — из pyrlyn-glass, Windows — из
pyrlyn-fluent, Linux — из pyrlyn-adwaita; ни один не содержит прикладной логики: то, что принадлежит
ketch, остаётся в `desktop/`.

```bash
mise install                   # JDK 21, Gradle, Conan
mise run build                 # всё: компиляция, тесты, ktlint, detekt
mise run test                  # модульные тесты для целей этой машины
mise run desktop               # приложение рабочего стола; KETCH_LOOK=fluent показывает вид другой системы
mise run package-dmg           # пакет приложения с release-сборкой ketch внутри
mise run format                # автоформатирование ktlint
mise run e2e                   # окно, настоящий ketch и подставной GitHub, каждый экран против эталона
mise run e2e-linux             # то же на Linux, в образе Docker на Colima
mise run e2e-windows           # то же в виртуальной машине Parallels Windows
```

Те же задачи Gradle доступны через `./gradlew`. Полный список задач — в
[Сборке](building.md).

`-Pe2e.record` на любой из трёх систем записывает эталоны вместо сравнения. Неудачное сравнение оставляет
`<screen>_compare.png` и `<screen>_actual.png` в `desktop/build/e2e`. Изменение, которое сдвигает экран, записывается на всех трёх
системах, потому что каждая рисует своими шрифтами, и каждый изменённый снимок просматривается до коммита.

## Правила

- Код, документация, комментарии, коммиты и текст PR — на английском.
- Портировать поведение, а не синтаксис. Каждый модульный и интеграционный тест Rust для перенесённого файла переносится
  в `kotlin.test`; фаза считается законченной, только когда они проходят на Mac.
- Тесты никогда не трогают настоящий `HOME`: корневая сборка направляет `HOME` и `KETCH_HOME` в
  `build/test-home` для каждого нативного прогона. В тестах нет сети.
- Всё, что содержит релиз, архив, манифест или реестр, — ненадёжный ввод; переносите
  каждую защиту из кода Rust (zip-slip, ограничения размера, проверка контрольных сумм) вместе с её тестом.
- Сторонние библиотеки стоят за нашим собственным интерфейсом, кроме собственного Kotlin (stdlib, kotlinx.*,
  Ktor), чтобы их можно было заменить отдельно.
- То, что приложение рабочего стола говорит человеку, живёт в
  `desktop/src/main/composeResources/values/strings.xml`, никогда как литерал в Kotlin. В начале файла
  соглашение об ключах и глоссарий. Командная строка остаётся английской.
- ktlint и detekt должны быть чистыми.
- Коммитьте небольшими зелёными шагами; каждое изменение заканчивается PR, когда у репозитория есть удалённый.
