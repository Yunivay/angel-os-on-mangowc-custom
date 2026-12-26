# mpvpaper (GhostNaN fork, 1.9)

Бинарники `mpvpaper` и `mpvpaper-holder` (x86_64, glibc) собраны на Arch Linux для `live-wall`.

- Upstream: https://github.com/GhostNaN/mpvpaper (GPL-3.0-or-later, см. `LICENSE`)
- `mpvpaper-holder` — лёгкий «сторож», который держит `mpvpaper` в stoplist, пока запущен
  полноэкранный контент (используется игровым режимом/живыми обоями).
- На Void есть готовый пакет `mpvpaper` (1.8, тот же форк с holder); на Arch/CachyOS — пакет
  `mpvpaper` в CachyOS-репозитории или сборка из исходников.

`install.sh` использует эти бинарники только если системного `mpvpaper` нет, а `ldd` находит
все зависимости.
