# angelos-overrides

Локальные правки поверх базы [AngelOS-Dotfiles](https://github.com/MixaDoDs/AngelOS-Dotfiles)
(live-конфиг `~/.config/quickshell/angelos` на 2026-12-26). В сам репозиторий база целиком
не входит (63 МБ) — здесь только файлы, отличающиеся от неё, в зеркальном пути
`quickshell/angelos/...`.

## Что внутри (16 файлов)

- `services/LiveWalls.qml`, `services/Wallpapers.qml`, `services/PaletteGenerator.qml`,
  `services/GoldenGate.qml` — интеграция живых обоев (`live-wall`/`mpvpaper`), палитр из обоев,
  метаданных.
- `scripts/wall-meta.py` — метаданные обоев.
- `modules/background/WallpaperView.qml`, `modules/wallpicker/WallCard.qml`,
  `modules/wallpicker/WallPickerWindow.qml`, `modules/settings/catalog/Wallpaper.qml`,
  `modules/settings/SetupAssistant.qml` — фон, выбор обоев, настройки, мастер.
- `modules/lock/NgoLock.qml`, `modules/lock/SaveLock.qml`, `modules/sidebar/PhoneSide.qml` — лок и сайдбар.
- `templates/keybinds/keybinds-common.kdl`, `templates/keybinds/keybinds-macos.kdl` — шаблоны клавиш.
- `README.md` — обновлённая документация AngelOS из live-конфига.

## Как наложить

Сначала установить базу AngelOS-Dotfiles (она кладёт `~/.config/quickshell/angelos`), затем:

```bash
./install.sh --with-angelos-overrides
```

или вручную:

```bash
cp -a angelos-overrides/quickshell/angelos/. ~/.config/quickshell/angelos/
```

Заменённые файлы `install.sh` сохраняет в `~/.angelos-mangowc-backup-<дата>/quickshell/angelos/...`.

> Осторожно: live-файлы сняты с базы, установленной в декабре 2026; `origin/main`
> AngelOS-Dotfiles может быть новее — если после обновления базы Quickshell ругается,
> сравните конфликтующие файлы и смержите правки вручную.
