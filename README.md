# Angel OS on MangoWC Custom

Мой Wayland-райс **Angel OS on MangoWC Custom**: **MangoWC (MangoWM)** + **Noctalia 5.8** + **Waybar**, терминалы, fish, Neovim, живые обои, тема SDDM, шрифты, иконки и скрипты для игрового режима.

![preview 1](screenshots/preview-1.jpg)
![preview 2](screenshots/preview-2.jpg)
![preview 3](screenshots/preview-3.jpg)

> Скриншоты — живая сессия MangoWC (1920×1080). Обои и живой фон лежат в `pictures/` (см. «Обои»); исходный архив `source.rar` не включён.

## Схема

```
                    ┌──────────────────────────────┐
                    │  SDDM  →  тема angelos       │  system/sddm/
                    │  (QML, xsetup.sh, capitaine) │
                    └──────────────┬───────────────┘
                                   │ сессия «Mango»
                                   ▼
  ┌────────────────────────────────────────────────────────────────────┐
  │ MangoWC 0.19.x (mango)                                             │
  │  home/.config/mango/  •  опц. mango-floatbar (floating_group_bar)  │
  │  autostart.sh: live-wall daemon + mango-game-mode auto             │
  └───────┬───────────────────────┬───────────────────────┬────────────┘
          │                       │                       │
          ▼                       ▼                       ▼
  ┌───────────────┐      ┌────────────────┐      ┌──────────────────┐
  │  Noctalia 5.8 │      │     Waybar     │      │   приложения     │
  │  бар, док,    │      │  (запасной,    │      │ foot/kitty/      │
  │  уведомления, │      │   echidna)     │      │ alacritty, fish, │
  │  обои, палитра│      └────────────────┘      │ nvim, btop, ...  │
  │  плагин       │                              └──────────────────┘
  │  mango-displays                              ┌──────────────────┐
  └───────┬───────┘                              │  Quickshell      │
          │                                      │  angelos (база   │
          ▼                                      │  + overlay)      │
  ┌────────────────┐      ┌────────────────┐     └──────────────────┘
  │ mpvpaper +     │◄─────│   live-wall    │
  │ mpvpaper-holder│      │  (Python)      │
  │ живые обои     │      └────────────────┘
  └────────────────┘
```

## Состав

| Что | Где | Комментарий |
|---|---|---|
| MangoWC (MangoWM) | `home/.config/mango/` | `config.conf`, `main.conf`, `autostart.sh`, `hardware/`, `mango/` (keymaps, rules, colors, animations, layout, titlebar, gaming), `noctalia.conf`, `KEYBINDS.md` |
| Noctalia 5.8 | `home/.config/noctalia/config.toml`, `home/.local/state/noctalia/settings.toml` | шелл, бар, виджеты, палитра из обоев, шаблоны тем приложений (`[theme.templates]`) |
| Плагин Noctalia | `home/.local/state/noctalia/plugins/materialized/community/mango-displays/` | `prponkshe/mango-displays` (правила мониторов из `~/.config/mango/hardware/output.conf`); запасная палитра `community-palettes/Oxocarbon.json` |
| Waybar | `home/.config/waybar/` | запасной бар, тема `echidna` |
| SDDM | `system/sddm/` | тема `angelos` (QML, `xsetup.sh`/`xsetup.py`, шрифты, фоны `walls/`) и `zz-angelos.conf` |
| Шрифты | `home/.fonts/`, `home/.local/share/fonts/` | Roboto, CustomTkinter, Inter, JetBrains Mono, пиксельные (Cozette, Pixeloid и др.) |
| Иконки и курсоры | `home/.local/share/icons/`, `home/.icons/` | `pixora`, `pixora-dark`, `ModernXP`, `Pixel-Amethyst/Golden/Linux-Cursor`, `angelOS-Frost/Pixel`, `pink-heart-cursors`, `angelos-folders-b`, `hicolor`, `default`; `~/.icons` — относительные симлинки |
| Терминалы | `home/.config/foot/`, `kitty/`, `alacritty/` | тема `noctalia` из палитры обоев + запасная `angelos` |
| Fish | `home/.config/fish/` | `config.fish`, `user.fish`, `conf.d/` (без `fish_variables`); приветствие в терминале — по режиму из настроек (`conf.d/angelos-fastfetch-custom.fish`) |
| CLI-конфиги | `home/.config/btop/`, `cava/`, `fastfetch/`, `dunst/`, `rmpc/`, `tmux/`, `nvim/`, `zathura/` | nvim — LazyVim; `btop` и `cava` — тема `noctalia`, цвета cava и его GLSL-шейдеров из палитры обоев; в `fastfetch/` — `config.angelos.jsonc` (режим 1) и `config.jsonc` (свой fastfetch, режим 3) |
| Прочее | `home/.config/qt6ct/`, `MangoHud/`, `environment.d/`, `gtk-3.0/`, `gtk-4.0/`, `fontconfig/`, `xdg-terminals.list` | Qt (qt6ct) и GTK3/4 (Nautilus и др.) — цвета `noctalia.css` из палитры обоев; тема/окружение AngelOS |
| Настройки | `home/.local/bin/angelos-custom-settings`, `home/.local/share/applications/ru.angelos.CustomSettings.desktop`, `home/.config/angelos-custom/` (создаётся при выборе) | приложение настроек в стиле AngelOS; первая настройка — Fastfetch (3 режима) |
| Скрипты | `home/.local/bin/` | `angelos-custom-settings`, `live-wall`, `mango-game-mode`, `nvibrant`, `hydra`, `r2modman` |
| Патч MangoWC | `mango-floatbar/` | `floating_group_bar.patch`, `build.sh` и README: сборка mango 0.19.14 с `floating_group_bar=1` (полоска-заголовок у плавающих окон) |
| Готовые бинарники | `extras/` | `extras/mpvpaper/` (mpvpaper + mpvpaper-holder 1.9, GhostNaN fork, GPLv3) и `extras/mango-floatbar/mango` (0.19.14 с патчем, x86_64 Arch) |
| Правки AngelOS | `angelos-overrides/` | 16 локальных файлов поверх [AngelOS-Dotfiles](https://github.com/MixaDoDs/AngelOS-Dotfiles): `LiveWalls`, `Wallpapers`, `GoldenGate`, `PaletteGenerator`, wallpicker, lock и др. |
| Пакеты | `packages/` | `arch.txt` (официальные Arch, 116 пакетов), `void.txt` (Void, проверено по репозиторию), `arch-explicit.txt`, `arch-foreign.txt`, `flatpak.txt` |
| Обои | `pictures/` | `AngelOS/`, `Pixel/`, `wallpapers/` (58 симлинков на наборы), `live-wallpapers/last-winter/` |
| Установка | `install.sh` | POSIX sh: зависимости + конфиги + обои + extras + SDDM + кэш шрифтов, с бэкапом |

## Установка

```bash
git clone https://github.com/Yunivay/angel-os-on-mangowc-custom.git
cd angel-os-on-mangowc-custom

sh install.sh --dry-run      # посмотреть, что будет сделано, ничего не меняя
sh install.sh                # всё: зависимости + конфиги + обои + extras + SDDM
sh install.sh --no-pictures  # без обоев (~103 МБ)
```

`install.sh` — обычный **POSIX sh**: работает и `./install.sh`, и `sh install.sh` (bash, dash и т.п.). По умолчанию он:

1. Определяет дистрибутив и ставит зависимости: **Arch** — `packages/arch.txt` через `pacman -S --needed`, **Void** — `packages/void.txt` через `xbps-install -Sy`; затем ставит python-модуль `nvibrant` (`pip install --user`, если его нет).
2. Копирует `home/` в `~` (включая `.config`, `.local/bin`, `.local/share/{fonts,icons}`, `.fonts`, `.icons`, `.local/state/noctalia`), заменяя в текстовых конфигах `/home/love` на ваш `$HOME`, если вы не `love`. Заменённые файлы сохраняются в `~/.angelos-mangowc-backup-YYYYMMDD-HHMMSS/`.
3. Копирует `pictures/` в `~/Pictures`.
4. Ставит готовые бинарники из `extras/`, только если `ldd` находит все библиотеки: `mpvpaper` + `mpvpaper-holder` (если системного `mpvpaper` нет) в `~/.local/bin`, `mango` в `~/.local/lib/mango-floatbar/mango` + симлинк `~/.local/bin/mango`.
5. Обновляет кэш шрифтов (`fc-cache -f`).
6. Через `sudo` кладёт тему SDDM в `/usr/share/sddm/themes/angelos` и `zz-angelos.conf` в `/etc/sddm.conf.d/` (старый конфиг — в `*.bak-<дата>`).

Флаги:

| Флаг | Что делает |
|---|---|
| `--dry-run` | показать план, ничего не записывая |
| `-y`, `--yes` | без вопросов (`pacman --noconfirm` / `xbps-install -y`) |
| `-v`, `--verbose` | печатать каждый новый/обновлённый файл |
| `--no-deps` | не ставить пакеты и `nvibrant` |
| `--only-deps` | только зависимости и выйти |
| `--no-pictures` | не копировать `pictures/` |
| `--no-system` | не трогать SDDM |
| `--no-extras` | не ставить бинарники из `extras/` |
| `--build-mango` | собрать `mango-floatbar` из исходников (`mango-floatbar/build.sh`) |
| `--with-angelos-overrides` | наложить `angelos-overrides/` на `~/.config/quickshell/angelos` (нужна база AngelOS-Dotfiles) |
| `-h`, `--help` | справка |

## Настройки: Fastfetch

![Настройки Angel OS Custom](screenshots/settings.jpg)

Небольшое приложение `angelos-custom-settings` (GTK4 + PyGObject, тёмная тема и палитра Noctalia) в стиле AngelOS. Открывается по **`Super+U`**, из меню приложений как **«Настройки Angel OS Custom»** или командой `angelos-custom-settings` (после перезапуска fish/перелогина; `~/.local/bin` уже в `PATH`). Окно плавающее, 1040×720, по центру — правило в `home/.config/mango/mango/rules.conf`.

Первая настройка — приветствие в новом терминале fish, три режима:

1. **AngelOS fastfetch** (по умолчанию) — дефолтный компактный fastfetch AngelOS: логотип-ангел, строки `gear.py` и сердечки. Конфиг `~/.config/fastfetch/config.angelos.jsonc`, он не зависит от вашего `config.jsonc`.
2. **pfetch** — простой `pfetch` (`pfetch-rs` в Arch, `pfetch` в Void).
3. **Свой fastfetch** — запускает ваш `fastfetch` с `~/.config/fastfetch/config.jsonc`; настройка этот файл не меняет.

Выбор хранится в `~/.config/angelos-custom/settings.conf` (`FASTFETCH_MODE=1|2|3`, по умолчанию 1) и применяется в новых терминалах. В окне есть живое превью вывода с цветами темы Noctalia (ANSI-цвета и выравнивание fastfetch). Если раньше в `~/.config/fish/user.fish` была своя `fish_greeting` (например, `pfetch`), удалите её — она перекрывает переключатель режимов.

Файлы:

- `home/.local/bin/angelos-custom-settings` — приложение настроек;
- `home/.local/share/applications/ru.angelos.CustomSettings.desktop` — пункт в меню приложений;
- `home/.config/fish/config.fish` + `home/.config/fish/conf.d/angelos-fastfetch-custom.fish` — `fish_greeting` выбирает режим;
- `home/.config/fastfetch/config.angelos.jsonc` — конфиг режима 1; `home/.config/fastfetch/config.jsonc` — ваш конфиг для режима 3;
- `home/.config/quickshell/angelos/scripts/gear.py` и `data/premium-gear.json` — два helper-файла для строк снаряжения в режиме 1, чтобы он работал и без полной базы AngelOS;
- `home/.config/mango/mango/rules.conf` — правило плавающего окна настроек; `home/.config/mango/mango/keymaps.conf` и `KEYBINDS.md` — бинд `Super+U`;
- `~/.config/angelos-custom/settings.conf` — выбор пользователя (в репозиторий не входит, создаётся при первом переключении).

## Зависимости

### Arch Linux

```bash
grep -vE '^\s*(#|$)' packages/arch.txt | sudo pacman -S --needed -
```

`packages/arch.txt` — официальные `core/extra/multilib`: `mangowm`, `noctalia`, `quickshell`, `waybar`, `wlroots0.20`, `scenefx`, `sddm`, `capitaine-cursors`, Qt6, PipeWire, `fish`, терминалы, CLI-утилиты, шрифты, GTK и build-tools для `mango-floatbar`. Всё проверено через `pacman -Si`.

Чего нет в официальных репозиториях Arch:

- **`mpvpaper`** (GhostNaN fork с `stoplist`/holder) — есть в репозитории CachyOS; в чистом Arch — AUR или сборка из исходников. `install.sh` при отсутствии `mpvpaper` кладёт бинарники из `extras/mpvpaper/`.
- `capitaine-cursors` есть в `extra` (нужен для `CursorTheme` в SDDM).
- `nvibrant` — python-модуль, ставится через `pip install --user`.
- `packages/arch-explicit.txt` (213 явных пакетов) и `packages/arch-foreign.txt` — снимок всей системы (включая AUR: `cbonsai`, `fetch-git`, `freshgram-bin`, `legcord`, `vscodium-bin`, `zed-bin` и debug-пакеты конкретного железа); копировать целиком не нужно.

### Void Linux (glibc, runit)

```bash
grep -vE '^\s*(#|$)' packages/void.txt | sudo xargs xbps-install -Sy
```

Или просто `sh install.sh` — на Void он сам вызовет `xbps-install`. Все имена в `packages/void.txt` проверены по репозиторию Void.

- Сервисы runit включаются симлинками в `/var/service/`: `dbus`, `elogind`, `polkitd`, `NetworkManager`, `sddm`, `bluetoothd`, `seatd`.
- **MangoWC** в Void есть: пакет `mangowc` (0.19.22). Патч `floating_group_bar` — только сборка `./mango-floatbar/build.sh`; готовый бинарник из `extras/mango-floatbar/` на Void, скорее всего, не подойдёт по `ldd` (Arch-зависимости) — `install.sh` это проверяет.
- **mpvpaper** в Void есть: пакет `mpvpaper` 1.8 (тот же GhostNaN fork, собирает и `mpvpaper-holder`).
- **Noctalia 5.8.0** в официальных репозиториях Void нет. Архив `noctalia-v5.8.0.tar.gz` в [релизах Noctalia](https://github.com/noctalia-dev/noctalia/releases/tag/v5.8.0) — это **исходники** (сборка meson по `BUILDING.md`), готового бинарника там нет. Нужен `noctalia` в `PATH`.
- `Waybar` в Void называется с большой буквы, `fish` — `fish-shell`, `neovim` — `neovim`, вместо `ttf-*` — `nerd-fonts-ttf`/`nerd-fonts-symbols-ttf`.
- `capitaine-cursors` в Void нет — SDDM возьмёт курсор по умолчанию (поправьте `CursorTheme` в `zz-angelos.conf`, если нужно).
- VSCodium / Zed — flatpak или tar-архивы.
- Если Void ставится на раздел с общим `/home`, конфиги из репозитория уже на месте — `install.sh` нужен только для чистой установки.

## Скрипты и зависимости

- `live-wall` — живые обои: связывает Noctalia и `mpvpaper`, состояние в `~/.local/state/`, видео в `~/Pictures/live-wallpapers/`. Ищет `mpvpaper` сначала в `~/.local/bin/mpvpaper`, затем в `PATH` (поэтому подходит и системный пакет, и бинарник из `extras/`). Также читает `~/.local/state/noctalia/settings.toml`.
- `mango-game-mode` — авто-игровой режим: следит за полноэкранными окнами через `mmsg watch` и переключает опции MangoWC; ручной тумблер `mango-game-mode toggle` (биндится на `Super+Shift+G`).
- `nvibrant` — обёртка `python3 -m nvibrant` (нужен python-модуль `nvibrant`, ставится `install.sh`).
- `hydra`, `r2modman` — обёртки для AppImage из `~/Applications/` (`Hydra.AppImage`, `r2modman.AppImage`), работают с `libfuse2` и без него.
- `angelos-custom-settings` — приложение настроек (см. раздел «Настройки: Fastfetch»).
- `fastfetch` в fish: приветствие запускает выбранный режим из настроек; обёртка `conf.d/angelos-fastfetch.fish` с анимацией `fastfetch_anim.py` (если установлена база AngelOS) остаётся для ручного вызова `fastfetch`.

## SDDM: тема angelos

- `system/sddm/themes/angelos/` — тема из `/usr/share/sddm/themes/angelos`: QML (`Main.qml`, `Greeter.qml`, `StreamLook.qml`, `QuietLook.qml`, `RetroLook.qml` …), шрифты Cozette/Pixeloid, фоны `walls/wide.jpg` и `walls/tall.jpg`, `xsetup.sh`/`xsetup.py`.
- `system/sddm/zz-angelos.conf`:
  ```ini
  [Theme]
  Current=angelos
  CursorTheme=capitaine-cursors

  [X11]
  DisplayCommand=/usr/share/sddm/themes/angelos/xsetup.sh
  ```
- `theme.conf`: `language=ru`, `look=stream` и др. `xsetup.py` читает `walls/theme.conf.user` и двигает курсор на основной монитор (нужен `python3`).

`install.sh` ставит тему и конфиг сам (через `sudo`). Отключить: `--no-system`. Вручную:

```bash
sudo rm -rf /usr/share/sddm/themes/angelos
sudo cp -a system/sddm/themes/angelos /usr/share/sddm/themes/angelos
sudo install -Dm644 system/sddm/zz-angelos.conf /etc/sddm.conf.d/zz-angelos.conf
```

## Noctalia: плагин, палитра и темы приложений

- Плагин `prponkshe/mango-displays` лежит готовым в `home/.local/state/noctalia/plugins/materialized/community/mango-displays/` (12 файлов: `plugin.toml`, `panel.luau`, `service.luau`, переводы и т.д.) и включён в `settings.toml` (`[plugins] enabled = ["prponkshe/mango-displays"]`).
- В `[plugin_settings."prponkshe/mango-displays"]` указан `monitor_rules_path = "/home/love/.config/mango/hardware/output.conf"` — `install.sh` заменит путь на ваш `$HOME`.
- Активная палитра генерируется **из текущих обоев**: `[theme] source="wallpaper"`, `wallpaper_scheme="m3-content"`, `mode="dark"`, `terminal_colors="palette"`. Палитра `Oxocarbon` (`community-palettes/Oxocarbon.json`, `community_palette="Oxocarbon"`) остаётся установленной запасной community-палитрой и на активную тему не влияет.
- В `[theme.templates]` (`home/.config/noctalia/config.toml`) включены встроенные шаблоны Noctalia: `builtin_ids = ["mango", "cava", "foot", "kitty", "alacritty", "gtk3", "gtk4", "qt", "btop"]`. При смене обоев/темы Noctalia сама перегенерирует файлы тем и вызывает хуки; вручную — `noctalia msg templates-apply`.
- Что обновляется от палитры обоев:
  - **MangoWC** — `~/.config/mango/noctalia.conf` (цвета рамок, сплитов, фокуса).
  - **Cava** — `~/.config/cava/themes/noctalia`, в `cava/config` стоит `theme = "noctalia"`; старые зелёные gradient-цвета wallust убраны. GLSL-шейдеры cava (`sdl_glsl`) получают `fg_color`, `bg_color`, `gradient_colors` из темы; в `shaders/eye_of_phi.frag` захардкоженные gold/blue заменены на цвета палитры.
  - **Терминалы** — `foot/themes/noctalia` (`include=` в `foot.ini`), `kitty/themes/noctalia.conf` (`include themes/noctalia.conf`), `alacritty/themes/noctalia.toml` (`import` в `alacritty.toml`, статический `[colors]` убран). Файлы `themes/angelos*` остаются как запасные.
  - **GTK / файловый менеджер** — `gtk-3.0/noctalia.css` и `gtk-4.0/noctalia.css`, подключаются через `gtk.css`; `gtk-theme-name=adw-gtk3-dark` (пакет `adw-gtk-theme` в `packages/arch.txt`; на Void тема берётся из `noctalia.css`, а `gtk-theme-name` можно убрать, если `adw-gtk3-dark` не установлена). Так Nautilus и другие GTK3/GTK4-приложения следуют палитре.
  - **Qt** — `qt6ct/colors/noctalia.conf`; в `qt6ct.conf` прописаны `color_scheme_path`, `custom_palette=true`, `style=Fusion` (`QT_QPA_PLATFORMTHEME=qt6ct` уже в `mango/main.conf`).
  - **btop** — `btop/themes/noctalia.theme`, `color_theme = "noctalia"` в `btop.conf`.
- Кэш `.catalog` и git-клон `sources/repo` в репозиторий не входят. Если Noctalia не увидит плагин — обновите список в менеджере плагинов (он уже в `materialized/community/`).

## Шрифты и иконки

- `home/.fonts/` — `Roboto-Regular.ttf`, `Roboto-Medium.ttf`, `CustomTkinter_shapes_font.otf`.
- `home/.local/share/fonts/angelos/` — `inter/`, `jetbrains-mono/`; `home/.local/share/fonts/pixel/` — пиксельные шрифты (Cozette, Pixeloid и др.).
- `home/.local/share/icons/` — `pixora`, `pixora-dark`, `ModernXP`, `Pixel-Amethyst`, `Pixel-Golden`, `Pixel-Linux-Cursor`, `angelOS-Frost`, `angelOS-Pixel`, `pink-heart-cursors`, `angelos-folders-b`, `hicolor`, `default`.
- `home/.icons/` — `default/index.theme` и относительные симлинки `../.local/share/icons/<name>` (в живом `~/.icons` они были абсолютными на `/home/love/...`). Курсор `capitaine-cursors` (21 МБ) не входит — он есть в пакете Arch `capitaine-cursors`.
- `install.sh` после копирования запускает `fc-cache -f ~/.local/share/fonts ~/.fonts`.

## Extras: mpvpaper и mango-floatbar

- `extras/mpvpaper/` — `mpvpaper` и `mpvpaper-holder` (GhostNaN fork 1.9, GPLv3, `LICENSE` рядом), собраны на Arch x86_64. `live-wall` их использует; `install.sh` копирует их в `~/.local/bin/`, только если системного `mpvpaper` нет и `ldd` проходит. На Void есть пакет `mpvpaper`; на Arch/CachyOS — `sudo pacman -S mpvpaper` (CachyOS repo) или сборка:
  ```bash
  git clone https://github.com/GhostNaN/mpvpaper && cd mpvpaper
  meson setup build --prefix=/usr/local && ninja -C build && sudo ninja -C build install
  ```
- `extras/mango-floatbar/mango` — MangoWC 0.19.14 с патчем `floating_group_bar=1` (x86_64, Arch). `install.sh` кладёт его в `~/.local/lib/mango-floatbar/mango` + симлинк `~/.local/bin/mango`, если `ldd` находит библиотеки (`libwlroots-0.20`, `scenefx` и др.); иначе остаётся системный `mango`/`mangowc`.
- Подробности и пересборка — `extras/README.md`, `mango-floatbar/README.md`, `mango-floatbar/build.sh`.

## Патч mango-floatbar

`mango-floatbar/README.md` — описание локальной сборки MangoWC (MangoWM) 0.19.14 с опцией `floating_group_bar=1`: полоска-заголовок только у плавающих окон, за неё можно тянуть окно ЛКМ. Патч — `mango-floatbar/floating_group_bar.patch` (4 файла: `parse.h`, `option_defs.c`, `client.c`, `arrange.c`).

Быстрая сборка на любой системе (нужны `git`, `meson`, `ninja`, `gcc`, `pkg-config` и заголовки `wlroots0.20`/`scenefx` — они в `packages/`):

```bash
./mango-floatbar/build.sh     # или sh mango-floatbar/build.sh
```

Скрипт клонирует mango 0.19.14, применяет патч и ставит `~/.local/lib/mango-floatbar/mango` + симлинк `~/.local/bin/mango` (и `mmsg` в `~/.local/bin`, если его нет в `PATH`). Или `sh install.sh --build-mango`.

## База AngelOS

Часть конфигов (`quickshell/angelos`, fish-функции `angelos-*`, GTK-темы) относится к базе [AngelOS-Dotfiles](https://github.com/MixaDoDs/AngelOS-Dotfiles). В этот репозиторий она целиком не входит (кроме конфигов из `home/` и двух helper-файлов `gear.py` + `premium-gear.json` для режима 1 Fastfetch), чтобы не дублировать 63 МБ `quickshell/angelos`. В `angelos-overrides/` лежат только мои локальные правки поверх неё — в основном интеграция живых обоев и палитр (`LiveWalls.qml`, `Wallpapers.qml`, `wall-meta.py` и т.д.). Порядок: сначала установить AngelOS-Dotfiles, затем `sh install.sh --with-angelos-overrides`.

## Обои

Всё лежит в `pictures/` и при установке копируется в `~/Pictures` (именно эти пути ждут Noctalia и `live-wall`):

- `pictures/AngelOS/` — 6 наборов обоев AngelOS (`01-angel` … `06-2004`, 39 МБ): дневные/ночные, 16:9, 21:9, 9:16, `release.json` и `.scene.json`.
- `pictures/Pixel/` — пиксельные обои.
- `pictures/wallpapers/` — готовые обои для Noctalia (`wallhaven-1q2zd1.jpg`, `wallhaven-vg8mo8.jpg`, `wallpaper.png`) + 58 относительных симлинков на наборы `AngelOS/`, `Pixel/` и постер живого фона. Каталог `~/Pictures/wallpapers` используется в `noctalia/config.toml` и `settings.toml`.
- `pictures/live-wallpapers/last-winter/` — живой фон «Last Winter» (`last-winter.mp4`, `poster.png`, `preview.gif`, `project.json`, `extras/`), ~58 МБ. Исходный архив `source.rar` (57 МБ) не включён. Автор исходника — канал Bilibili «大污师DWS» (vsthemes.org), оригинальная иллюстрация — Pixiv ID 65204496 (しおん); см. `project.json`.

Из-за обоев репозиторий весит ~226 МБ; для лёгкой установки — `--no-pictures` или клонирование с `--filter=blob:none`.

## Что не входит

- Профили браузеров и `.xpi` расширений.
- Исходный архив живого фона `source.rar` (57 МБ; сам `last-winter.mp4` включён).
- AppImage, кэши (`.catalog`, `__pycache__`), `clipboard`, история уведомлений, секреты, история fish, `fish_variables`.
- База `quickshell/angelos` целиком (63 МБ; есть overlay из 16 файлов).
- Курсор `capitaine-cursors` (21 МБ; пакет `capitaine-cursors` в Arch, в Void аналога нет).
- `quickshell/angelos` и прочие пакеты, которые ставятся пакетным менеджером; в `extras/` лежат только `mpvpaper` и `mango-floatbar`.

## Благодарности

- [MangoWC / MangoWM](https://github.com/mangowm/mango) — композитор.
- [Noctalia](https://github.com/noctalia-dev/noctalia) — шелл.
- [GhostNaN/mpvpaper](https://github.com/GhostNaN/mpvpaper) — `mpvpaper` с `stoplist`/holder (GPLv3).
- [AngelOS-Dotfiles](https://github.com/MixaDoDs/AngelOS-Dotfiles) — база райса (quickshell, темы).
- [LazyVim](https://github.com/LazyVim/LazyVim) — стартер для конфига Neovim.

---

Сделано нейросетью.
