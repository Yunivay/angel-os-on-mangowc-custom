# mango-floatbar

## Быстрая сборка

    ./mango-floatbar/build.sh

Скрипт клонирует mango 0.19.14, применяет `floating_group_bar.patch` и ставит
бинарник в `~/.local/lib/mango-floatbar/mango` + симлинк `~/.local/bin/mango`.
Готовый бинарник для Arch x86_64 лежит в `extras/mango-floatbar/mango`; `install.sh`
копирует его, только если `ldd` находит все библиотеки (на Void и других системах
собирайте `build.sh` или ставьте пакет `mangowc`).


Локальная сборка mango 0.19.14 с одним дополнительным параметром конфига:

    floating_group_bar=1

Он показывает полоску-заголовок (group bar) только у плавающих окон.
За эту полоску окно можно тянуть обычной ЛКМ, как в Windows. Клик по
крестику закрывает окно. На тайловых окнах полоски нет, их поведение
не меняется.

## Что установлено

- бинарник: `~/.local/lib/mango-floatbar/mango`
- симлинк:   `~/.local/bin/mango` (он раньше `/usr/bin/mango` в PATH,
  поэтому сессия Mango из SDDM запускает именно его)
- конфиг:    `~/.config/mango/mango/titlebar.conf`
  (подключён строкой `source=./mango/titlebar.conf` в `config.conf`)

## Откат

    rm ~/.local/bin/mango

После этого снова запускается системный `/usr/bin/mango`. Строка
`floating_group_bar=1` в конфиге для него безвредна: он ругается
"Unknown keyword", но конфиг принимает и стартует.

## Пересборка (например, после обновления системы)

Нужны исходники mango именно версии 0.19.14 и meson/ninja
(в системе их может не быть; ставились во временный venv).

    git clone --depth 1 --branch 0.19.14 https://github.com/mangowm/mango
    cd mango

Правки:

1. `include/mango/config/parse.h`, после `int32_t always_show_group_bar;`:

       int32_t floating_group_bar;

2. `src/config/option_defs.c`, рядом с `always_show_group_bar`:

       } else if (strcmp(key, "floating_group_bar") == 0) {
           config->floating_group_bar = atoi(value);

   в `set_value_default()`:

       config.floating_group_bar = 0;

   в блоке клампов:

       config.floating_group_bar =
           CLAMP_INT(config.floating_group_bar, 0, 1);

3. `src/manage/client.c`, в `client_wants_group_bar()` перед
   `return config.always_show_group_bar;`:

       if (c->isfloating && config.floating_group_bar)
           return true;

4. `src/layout/arrange.c` — синхронизировать видимость бара у всех
   клиентов, у которых он создан (иначе полоска не появляется при
   переводе окна во floating и не исчезает при обратном переводе):

       if (c->group_bar) {
           client_check_tab_node_visible(c);
       }

Сборка и установка:

    meson setup build .
    ninja -C build
    strip -s build/mango -o /tmp/mango-stripped
    install -m755 /tmp/mango-stripped ~/.local/lib/mango-floatbar/mango

Симлинк `~/.local/bin/mango` уже создан и указывает на этот файл.
