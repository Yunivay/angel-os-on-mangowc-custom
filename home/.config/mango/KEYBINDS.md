# Mango keybindings (Noctalia shell)

`Mod` = **Super/Win**.

## Запуск
- `Super+Return` — foot
- `Super+D` — fuzzel
- `Super+Space` — лаунчер Noctalia (`noctalia msg panel-toggle launcher`)
- `Super+E` — файловый менеджер (Nautilus)

## Окна
- `Super+Q` — закрыть
- `Super+Z` — свернуть (в scratchpad)
- `Super+Shift+Z` — восстановить
- `Super+Shift+Space` — плавающее/в ряд
- `Super+F` — полный экран
- `Super+←/→/↑/↓` — фокус по направлению

## Столы 1–9
- `Super+1…9` — перейти
- `Super+Shift+1…9` — перенести окно

## Обои и настройки (Noctalia)
- `Super+Shift+Return` — выбрать обои (панель выбора обоев Noctalia; там все 61 обои из `~/Pictures/wallpapers`, включая живые `last-winter.png`; цвета и Mango-тема обновляются автоматически)
- `Super+Alt+Return` / `Super+Alt+←` — предыдущие обои (Noctalia)
- `Super+Alt+→` — следующие обои (Noctalia)
- `Super+Alt+R` — случайные обои (Noctalia)
- `Super+Alt+L` — вкл/выкл живые обои (видео `mpvpaper`; пауза оставляет статичный постер)
- `Super+S` — настройки Noctalia (`noctalia msg settings-toggle`)
- `Super+U` — настройки Angel OS Custom (Fastfetch: AngelOS / pfetch / свой)

## Живые обои (Noctalia + mpvpaper)
- `live-wall set last-winter` — включить живые обои (постер `last-winter.png` в панели Noctalia)
- `live-wall list` — список живых обоев
- `live-wall status` — что сейчас играет и какой обои выбраны
- `live-wall pause` / `live-wall resume` — пауза / продолжить видео
- Видео, постер и исходники лежат в `~/Pictures/live-wallpapers/last-winter/`, в `~/Pictures/wallpapers/last-winter.png` — ссылка на постер
- Выбор любых обычных (статических) обоев в Noctalia автоматически останавливает видео; выбор `last-winter.png` запускает его снова
- Демон запускается из `~/.config/mango/autostart.sh` и восстанавливает живые обои после входа

## Монитор (Noctalia Mango Displays)
- `Super+P` — панель монитора: разрешение и частота, масштаб, вкл/выкл, зеркалирование; шестерёнка — поворот, VRR, HDR, ICC, custom-режим
- `Super+Shift+P` — расположение мониторов (`wdisplays`)
- Значок монитора на панели: ЛКМ — та же панель, ПКМ — `wdisplays`
- Изменения сразу применяются и сохраняются в `~/.config/mango/hardware/output.conf`

## Игры (MangoWM)
- Автоматически, пока на экране полноэкранная игра или видео, «игровой режим» выключает эффекты композитора (анимации, blur, тени), а после закрытия возвращает их. Демон `mango-game-mode auto` запускается из `~/.config/mango/autostart.sh`.
- `Super+Shift+G` — вручную вкл/выкл игровой режим (удобно для borderless-игр; при следующем запуске/закрытии полноэкранного окна снова рулит автоматика).
- `mango-game-mode status` — показать состояние игрового режима.
- Tearing разрешён только полноэкранным окнам по запросу (`allow_tearing=2` в `~/.config/mango/mango/gaming.conf`); конкретной игре можно навязать правилом `window_rule=force_tearing:1,title:...`.
- MangoHud: конфиг `~/.config/MangoHud/MangoHud.conf`; в Steam-параметрах запуска `gamemoderun mangohud %command%`; `F11` — скрыть/показать оверлей.

## Скриншоты (Noctalia)
- `Super+Shift+S` — область (`noctalia msg screenshot-region`)
- `Print` — весь экран (`noctalia msg screenshot-fullscreen`)

## Медиа
- Крутилка громкости / `XF86AudioRaiseVolume` / `LowerVolume` — громкость (`wpctl`)
- `XF86AudioMute` — звук вкл/выкл
- `XF86AudioMicMute` — микрофон вкл/выкл
- `XF86AudioPlay` / `Next` / `Prev` — плеер (`playerctl`)

## Служебное
- `Super+Shift+R` — перезагрузить конфиг Mango
- `Super+Shift+E` — выйти из Mango

## Мышь
- `ЛКМ` за заголовок плавающего окна — двигать (как в Windows)
- `Super+ЛКМ` — двигать плавающее окно за любое место
- `Super+ПКМ` — ресайз плавающего окна
- Кнопка `×` в заголовке плавающего окна — закрыть

Теги 3 и 4 открывают новые окна плавающими; остальные — `dwindle`.
