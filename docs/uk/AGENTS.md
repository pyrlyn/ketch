# AGENTS.md — ketch

Переклад [англійського AGENTS.md](../../AGENTS.md). Джерело істини — англійський текст.

Якщо вище в дереві є `AGENTS.md` або `CLAUDE.md`, дотримуйтесь і його; у разі конфлікту запитайте творця.

Інші переклади: [English](../../AGENTS.md), [Русский](../ru/AGENTS.md).

## Що це за проєкт

Порт [ketch](https://github.com/pyrlyn/ketch) (Rust) на Kotlin: ядро і командний рядок `ketch`
на Kotlin/Native і одна програма Compose Multiplatform (JVM) замість програм SwiftUI і WinUI.
ketch встановлює інструменти командного рядка й програми прямо з релізів GitHub,
з перевіркою опублікованої контрольної суми, з версіями та чистим вилученням.

Джерело істини для поведінки — дерево Rust у `../ketch`. Порт зберігає командний рядок,
його вивід, TOML конфігурації й маніфесту, `ketch.lock`, `state.json`, розкладку `~/.ketch` і
`stats.db` взаємозамінними з Rust ketch.

## Де що лежить

| Шлях | Що це |
| --- | --- |
| `ketch-core/` | Порт `crates/ketch-core`; пакет `ketch.core.<rust module>` |
| `ketch/` | Виконуваний файл `ketch`; порт `src/` (`cli.rs`, `cmd/`, `ui.rs`, …) |
| `ketch-wire/` | Записи й протокол JSON-lines між `ketch serve` і програмою стільниці (порт поверхні `crates/ketch-ffi`); збирається для native і jvm |
| `desktop/` | Програма Compose (JVM); запускає нативний `ketch`. Glass на macOS (`ui/glass/`), Fluent на Windows (`ui/fluent/`), Adwaita на Linux (`ui/adwaita/`), Material 3 в інших випадках (`ui/screens/`) |
| `desktop/e2e/` | Дані наскрізних тестів, еталонні знімки кожної системи та запуски Linux і Windows; самі тести в `desktop/src/test/kotlin/ketch/desktop/e2e/` |
| `buildSrc/` | Convention-плагіни `ketch.kmp` і `ketch.compose` |
| `plan/` | Задачі, по теці на задачу; `plan/README.md` містить карту порту й рішення |

## Дизайн

Платформні вигляди програми стільниці спроєктовано в Figma.

### Windows (Fluent)

Вигляд Windows спроєктовано в Figma:
[ketch Store — Windows 11](https://www.figma.com/design/gZ6nDsVkPPKjGlZSdbEPdq).

| Сторінка | Що це |
| --- | --- |
| [Foundations](https://www.figma.com/design/gZ6nDsVkPPKjGlZSdbEPdq?node-id=2-2) | Змінні `Color` (режими Light / Dark) і `Size`, текстові стилі, стилі ефектів (Acrylic window, flyout, card glass) |
| [UI Kit](https://www.figma.com/design/gZ6nDsVkPPKjGlZSdbEPdq?node-id=2-3) | Бібліотека компонентів Ketch Windows 11: іконки, Button, StatusBadge, TextBox, ToggleSwitch, NavigationItem, TitleBar, AppIcon, ListItem, SettingsCard, AppTile, ContentDialog та інші |
| [Screens](https://www.figma.com/design/gZ6nDsVkPPKjGlZSdbEPdq?node-id=2-4) | Кожен екран програми, зібраний лише з екземплярів UI Kit, плюс копія Discover у темному режимі |

Коли ви працюєте над виглядом Windows (`desktop/…/ui/fluent/`):

- Спочатку прочитайте екран у Figma (Figma MCP `get_design_context` / `get_screenshot` на фреймі)
  і збирайте його з відповідного компонента `pyrlyn-fluent`; опис компонента UI Kit
  каже, для чого він.
- Кольори, відступи й радіуси в коді беруться з `desktop/design/tokens.json`. У кожної змінної Figma
  CSS-ім'я вказано як code syntax (`var(--accent)`); якщо вони розходяться, перемагає `tokens.json`,
  а виправляти потрібно змінну в Figma.
- Нові екрани або компоненти в Figma збираються з екземплярів UI Kit і прив'язуються до його змінних
  і стилів, ніколи із сирих кольорів або відв'язаних копій. Спочатку додайте відсутній елемент до UI Kit,
  потім використовуйте його.
- У Figma використовується Open Sans, бо Segoe UI Variable там недоступний; програма використовує
  системний Segoe UI Variable.

### Linux (Adwaita)

Вигляд Linux (`desktop/.../ui/adwaita/`, компоненти з pyrlyn-adwaita) відповідає дизайну
**Ketch Linux**, стилю матового скла GNOME/libadwaita.

- Figma: <https://www.figma.com/design/kjFRSE8wBULXeegP5pl7bf>
  - Сторінка **UI Kit**: змінні (`Ketch Linux · Color`, `Ketch Linux · Size`), текстові й ефектні
    стилі, 37 іконок і 29 компонентів із варіантами та властивостями (Button, StatusPill, Switch,
    ActionRow, HeaderBar, Dialog, FormField, …).
  - Сторінка **Screens**: 13 фреймів стільниці з екземплярів набору. Discover, Installed, Updates,
    Activity, Main menu, Package detail, Doctor, Settings, Uninstall dialog, Sign in, Create
    account, Profile, Account settings.
- Дизайн-система з токенами, специфікаціями компонентів і нотатками щодо використання:
  <https://claude.ai/artifact/48tdpYBEYVGL7pYjbGSjrw>
- Інтерактивне полотно тих самих екранів: <https://claude.ai/artifact/QyfBhRwhfGjJAFFKotsaKw>

Правила для агентів:

- Прочитайте файл Figma (Figma MCP: `get_design_context`, `get_screenshot`,
  `get_variable_defs`) перш ніж збирати або змінювати екран Linux.
- Зіставляйте змінні Figma з токенами теми. Не зашивайте кольори, радіуси чи відступи.
- Коли екрану потрібно те, чого немає в наборі, додайте це на сторінку UI Kit як компонент, потім
  поставте його екземпляр на екран.
- Тримайте стиль плоским: іконки, значки статусу й плитки дока використовують суцільний колір плюс тінь 1–2 px.
  Глибина є лише у шпалер і скла вікна.
- Використовуйте прийоми GNOME: панель заголовка з перемикачем видів, гамбургер головного меню, списки в рамці та
  перемикачі GNOME. Не робіть це схожим на Windows або iOS.

## Збірка й тести

Встановіть [mise](https://mise.jdx.dev/), потім виконайте `mise install` у цьому репозиторії (версії
закріплено в `mise.toml`). Так з'являються JDK 21, Gradle і Conan. Спільні збірки Kotlin
(`shared-settings`, `pyrlyn-kit`, `pyrlyn-snapshot`, `pyrlyn-glass`, `pyrlyn-fluent` і
`pyrlyn-adwaita`) як і раніше беруться з `packages/`, які шукаються в будь-якому каталозі-предку (або
`SHARED_SETTINGS_DIR`, `KOTLIN_KIT_DIR`, `KOTLIN_SNAPSHOT_DIR`, `KOTLIN_GLASS_DIR`,
`KOTLIN_FLUENT_DIR`, `KOTLIN_ADWAITA_DIR`). Файли, TOML, YAML, semver, HTTP і SQLite приходять із
pyrlyn-kit: змінюйте їх там, а не тут. Компоненти Glass — з pyrlyn-glass, Windows — з
pyrlyn-fluent, Linux — з pyrlyn-adwaita; жоден не містить прикладної логіки: те, що належить
ketch, лишається в `desktop/`.

```bash
mise install                   # JDK 21, Gradle, Conan
mise run build                 # усе: компіляція, тести, ktlint, detekt
mise run test                  # модульні тести для цілей цієї машини
mise run desktop               # програма стільниці; KETCH_LOOK=fluent показує вигляд іншої системи
mise run package-dmg           # пакет програми з release-збіркою ketch усередині
mise run format                # автоформатування ktlint
mise run e2e                   # вікно, справжній ketch і підставний GitHub, кожен екран проти еталона
mise run e2e-linux             # те саме на Linux, в образі Docker на Colima
mise run e2e-windows           # те саме у віртуальній машині Parallels Windows
```

Ті самі задачі Gradle доступні через `./gradlew`. Повний список задач — у
[Збірці](building.md).

`-Pe2e.record` на будь-якій із трьох систем записує еталони замість порівняння. Невдале порівняння залишає
`<screen>_compare.png` і `<screen>_actual.png` у `desktop/build/e2e`. Зміну, яка зсуває екран, записують на всіх трьох
системах, бо кожна малює своїми шрифтами, і кожен змінений знімок переглядають до коміту.

## Правила

- Код, документація, коментарі, коміти й текст PR — англійською.
- Портувати поведінку, а не синтаксис. Кожен модульний та інтеграційний тест Rust для перенесеного файла переноситься
  у `kotlin.test`; фаза вважається завершеною, лише коли вони проходять на Mac.
- Тести ніколи не чіпають справжній `HOME`: коренева збірка спрямовує `HOME` і `KETCH_HOME` у
  `build/test-home` для кожного нативного прогону. У тестах немає мережі.
- Усе, що містить реліз, архів, маніфест або реєстр, — ненадійне введення; переносьте
  кожен захист із коду Rust (zip-slip, обмеження розміру, перевірка контрольних сум) разом із його тестом.
- Сторонні бібліотеки стоять за нашим власним інтерфейсом, окрім власного Kotlin (stdlib, kotlinx.*,
  Ktor), щоб їх можна було замінити окремо.
- Те, що програма стільниці каже людині, живе в
  `desktop/src/main/composeResources/values/strings.xml`, ніколи як літерал у Kotlin. На початку файла
  угода про ключі й глосарій. Командний рядок лишається англійським.
- ktlint і detekt мають бути чистими.
- Комітьте невеликими зеленими кроками; кожна зміна закінчується PR, коли в репозиторію є віддалений.
