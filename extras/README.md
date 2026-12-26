# extras/

Готовые бинарники и патчи, которые нужны райсу, но которых нет в официальных репозиториях
(или они там другой версии). Сами бинарники — x86_64 glibc, собраны на Arch Linux.

## `mpvpaper/`

`mpvpaper` + `mpvpaper-holder` из форка [GhostNaN/mpvpaper](https://github.com/GhostNaN/mpvpaper)
(версия 1.9, с `stoplist`/holder — именно его использует `live-wall`). Лицензия GPLv3 —
`mpvpaper/LICENSE`.

- Arch / CachyOS: в CachyOS-репозитории есть пакет `mpvpaper`; в чистом Arch — AUR или
  исходники.
- Void: официальный пакет `mpvpaper` (та же версия форка, с `mpvpaper-holder`).
- Если пакета нет: `install.sh` проверяет `ldd` у бинарников из `extras/mpvpaper/` и, если
  все библиотеки на месте, кладёт их в `~/.local/bin/`. Иначе собрать из исходников:
  ```bash
  git clone https://github.com/GhostNaN/mpvpaper
  cd mpvpaper
  meson setup build --prefix=/usr/local && ninja -C build && sudo ninja -C build install
  ```

## `mango-floatbar/`

`mango` 0.19.14 с патчем `floating_group_bar=1` (полоска-заголовок у плавающих окон).
Патч и сборка — в `mango-floatbar/` (`build.sh`, `floating_group_bar.patch`, `README.md`).

- `install.sh` копирует готовый бинарник в `~/.local/lib/mango-floatbar/mango` и делает
  симлинк `~/.local/bin/mango`, только если `ldd` находит все библиотеки.
- Если не подходит (например, Void, где нет `libsystemd.so.0`) — сборка `./mango-floatbar/build.sh`
  из исходников либо системный пакет `mangowc` (Void) / `mangowm` (Arch).
