#!/bin/sh
# Собрать MangoWC 0.19.14 с опцией floating_group_bar=1 и установить в ~/.local.
# Зависимости: git, meson, ninja, gcc, pkg-config + заголовки wlroots0.20/scenefx/wayland.
set -eu

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
VERSION=0.19.14
UPSTREAM=https://github.com/mangowm/mango

for cmd in git meson ninja gcc pkg-config; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "!! не найдено: $cmd (поставьте пакеты из packages/)" >&2
        exit 1
    fi
done

TMP=$(mktemp -d "${TMPDIR:-/tmp}/mango-floatbar.XXXXXX")
trap 'rm -rf "$TMP"' EXIT INT TERM

echo "==> clone mango $VERSION"
git clone --depth 1 --branch "$VERSION" "$UPSTREAM" "$TMP/mango"
cd "$TMP/mango"
git apply "$HERE/floating_group_bar.patch"

echo "==> build"
meson setup build . >/dev/null
ninja -C build

mkdir -p "$HOME/.local/lib/mango-floatbar" "$HOME/.local/bin"
if command -v strip >/dev/null 2>&1; then
    strip -s build/mango -o "$TMP/mango-stripped"
else
    cp build/mango "$TMP/mango-stripped"
fi
install -m755 "$TMP/mango-stripped" "$HOME/.local/lib/mango-floatbar/mango"
ln -sfn ../lib/mango-floatbar/mango "$HOME/.local/bin/mango"

if ! command -v mmsg >/dev/null 2>&1; then
    install -m755 build/mmsg "$HOME/.local/bin/mmsg"
    echo "==> mmsg не найден в PATH — установлен в ~/.local/bin/mmsg"
fi

echo "==> готово: $HOME/.local/bin/mango -> ../lib/mango-floatbar/mango"
"$HOME/.local/bin/mango" -v 2>&1 | head -1 || true
