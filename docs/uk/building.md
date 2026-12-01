# Збірка

Переклад [англійської сторінки Building](../building.md). Джерело істини — англійський текст.

Версії інструментів закріплено в [`mise.toml`](../../mise.toml) у корені репозиторію. Встановіть
[mise](https://mise.jdx.dev/), потім виконайте тут `mise install`: так з'являються JDK 21 (Temurin),
Gradle і Conan. Ті самі задачі Gradle лишаються доступні через `./gradlew`, коли ці інструменти
є в `PATH`.

У Windows mise за замовчуванням запускає задачі через `cmd /c`, який не може запустити `./gradlew` або shell-скрипти в `scripts/ci`. Використовуйте `mise run --shell 'bash -c' <task>` (Git bash). CI завжди передає цей прапорець.


Збірці також потрібні шість спільних збірок у `packages/` робочої області (`../../packages/` від
основного checkout): `shared-settings` дає спільні налаштування Kotlin/Native, ktlint, detekt і
необов'язковий віддалений кеш збірки; `pyrlyn-kit` дає бібліотеки TOML, YAML, semver, HTTP і SQLite;
`pyrlyn-snapshot` дає snapshot-перевірки, які використовують тести; `pyrlyn-glass`, `pyrlyn-fluent` і
`pyrlyn-adwaita` дають компоненти виглядів програми стільниці для macOS, Windows і Linux. Кожен каталог вище збірки переглядається в пошуках
`packages/`, тому вкладене worktree теж їх знаходить; задайте `SHARED_SETTINGS_DIR`, `KOTLIN_KIT_DIR`,
`KOTLIN_SNAPSHOT_DIR`, `KOTLIN_GLASS_DIR`, `KOTLIN_FLUENT_DIR` або `KOTLIN_ADWAITA_DIR`, якщо вони лежать
в іншому місці.

```bash
mise install
mise run build
./ketch/build/bin/macosArm64/debugExecutable/ketch.kexe --version
mise run desktop
mise run package-dmg
```

`-Pdiffuser.allTargets=true` додає цілі Linux. `mise run release` лінкує постачуваний
release-двійковий файл. `package-dmg` (або `package-deb`, `package-msi` на цих машинах) збирає програму стільниці
з release-збіркою `ketch` усередині; `mise run desktop` використовує ту саму, а `:desktop:hotRun` — налагоджувану,
якщо `KETCH_EXE` не вказує іншу.

Налагоджуваний виконуваний файл Kotlin/Native лежить у `ketch/build/bin/<target>/debugExecutable/ketch.kexe`
(або `ketch.exe` на Windows), де `<target>` — це `macosArm64`, `linuxX64`, `linuxArm64` або `mingwX64`.

## Задачі mise

| Задача | Що запускає |
| --- | --- |
| `mise install` | Встановлює версії з `mise.toml` (JDK, Gradle, Conan). |
| `mise run build` | `./gradlew build`: компіляція, тести, ktlint, detekt. |
| `mise run test` | `./gradlew test`: модульні тести для цілей цієї машини. |
| `mise run desktop` | `./gradlew :desktop:run`. |
| `mise run package-dmg` / `package-deb` / `package-msi` | Пакет програми стільниці з release-збіркою `ketch` усередині. |
| `mise run release` | `./gradlew :ketch:linkReleaseExecutableMacosArm64`: постачуваний release-двійковий файл із повною оптимізацією всієї програми. |
| `mise run release-fast` | Те саме лінкування з кешу release-двійкових файлів Kotlin/Native; лише для розробки й CI, не для постачання. |
| `mise run lint` | `./gradlew ktlintCheck detekt` |
| `mise run format` | `./gradlew ktlintFormat` |
| `mise run e2e` | `./gradlew :desktop:e2e` |
| `mise run e2e-linux` | `desktop/e2e/linux/run.sh`: ті самі тести в образі Docker на Colima. |
| `mise run e2e-windows` | `desktop/e2e/windows/run.sh`: ті самі тести у віртуальній машині Parallels Windows. |
| `mise run ci-linux` / `ci-macos` / `ci-windows` | Команди Gradle платформового CI (тести й release-лінкування). |
| `mise run konan-bootstrap -- <tasks>` | Прогріває інструментарій Kotlin/Native. |
| `mise run smoke -- <target> [exe]` | Перевіряє, що release CLI повідомляє версію проєкту. |

## Тести

```bash
mise run build                 # усе: компіляція, тести, ktlint, detekt
mise run test                  # модульні тести для цілей цієї машини
mise run e2e                   # програма стільниці, справжній ketch, порівняння знімків
```

Тести ніколи не чіпають справжній `HOME`: збірка спрямовує `HOME` і `KETCH_HOME` у `build/test-home`
для кожного нативного прогону, і жоден тест не використовує мережу.

`:desktop:e2e` відокремлений від `test`, бо йому потрібен злінкований `ketch` і він порівнює екрани
з еталонами, які чинні лише на системі, де їх записали (`desktop/e2e/references/<system>/`).
`mise run e2e-linux` запускає ті самі тести в образі Docker на Colima, а
`mise run e2e-windows` — у віртуальній машині Parallels Windows. `-Pe2e.record` на будь-якій із трьох систем записує еталони
замість порівняння. Невдале порівняння залишає `<screen>_compare.png` і `<screen>_actual.png`
у `desktop/build/e2e`.
