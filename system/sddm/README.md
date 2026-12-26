# SDDM: тема angelos

- `themes/angelos/` — тема SDDM из `/usr/share/sddm/themes/angelos` (QML, шрифты Cozette/Pixeloid,
  фоны `walls/wide.jpg` и `walls/tall.jpg`, `xsetup.sh`/`xsetup.py`).
- `zz-angelos.conf` — конфиг из `/etc/sddm.conf.d/zz-angelos.conf`:
  ```ini
  [Theme]
  Current=angelos
  CursorTheme=capitaine-cursors

  [X11]
  DisplayCommand=/usr/share/sddm/themes/angelos/xsetup.sh
  ```

`install.sh` сам (через `sudo`) кладёт тему в `/usr/share/sddm/themes/angelos`, а конфиг —
в `/etc/sddm.conf.d/zz-angelos.conf` (старый конфиг бэкапится в `*.bak-<дата>`).
Отключить: `./install.sh --no-system`.

Вручную:

```bash
sudo rm -rf /usr/share/sddm/themes/angelos
sudo cp -a system/sddm/themes/angelos /usr/share/sddm/themes/angelos
sudo install -Dm644 system/sddm/zz-angelos.conf /etc/sddm.conf.d/zz-angelos.conf
```

`CursorTheme=capitaine-cursors`: в Arch пакет `capitaine-cursors` есть в extra; в Void его нет —
SDDM просто возьмёт курсор по умолчанию (или поправьте строку `CursorTheme`).
Для `xsetup.py` нужен `python3`; сам скрипт читает `walls/theme.conf.user` и двигает курсор
на основной монитор.
