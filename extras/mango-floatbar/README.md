# mango-floatbar 0.19.14 (x86_64, Arch)

Готовый бинарник `mango` с патчем `floating_group_bar=1` (см. `mango-floatbar/README.md`
и `mango-floatbar/floating_group_bar.patch` в корне репозитория).

`install.sh` копирует его в `~/.local/lib/mango-floatbar/mango` и создаёт симлинк
`~/.local/bin/mango -> ../lib/mango-floatbar/mango`, только если `ldd` находит все
библиотеки (на Arch с `wlroots0.20`/`scenefx` — да; на Void скорее всего нет).
Для пересборки на любой системе: `./mango-floatbar/build.sh`.
