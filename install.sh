#!/bin/sh
# Angel OS on MangoWC Custom — установщик.
# Работает в POSIX sh: и `./install.sh`, и `sh install.sh`.
set -eu

REPO_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

DRY_RUN=0
YES=0
VERBOSE=0
WITH_DEPS=1
WITH_PICTURES=1
WITH_SYSTEM=1
WITH_EXTRAS=1
WITH_OVERLAYS=0
ONLY_DEPS=0
BUILD_MANGO=0

usage() {
    cat <<'EOF'
Usage: sh install.sh [options]

  По умолчанию: зависимости (pacman/xbps) + конфиги в ~ + обои в ~/Pictures
  + бинарники mpvpaper/mango-floatbar + тема SDDM (через sudo).

  --dry-run                  показать, что будет сделано, ничего не меняя
  --yes, -y                  не спрашивать подтверждений (pacman/xbps: --noconfirm/-y)
  --verbose, -v              печатать каждый новый/обновлённый файл
  --no-deps                  не устанавливать пакеты (и nvibrant)
  --only-deps                только установить зависимости и выйти
  --no-pictures              не копировать pictures/ (обои и живые обои, ~103 МБ)
  --no-system                не трогать SDDM (/usr/share/sddm, /etc/sddm.conf.d)
  --no-extras                не ставить готовые бинарники mpvpaper/mango-floatbar
  --build-mango              собрать mango-floatbar 0.19.14 из исходников (meson/ninja)
  --with-angelos-overrides   наложить angelos-overrides/ на ~/.config/quickshell/angelos
                             (сначала должен быть установлен AngelOS-Dotfiles)
  -h, --help                 эта справка

Примеры:
  sh install.sh --dry-run
  sh install.sh --yes
  sh install.sh --no-deps --no-system --no-pictures   # только конфиги
EOF
}

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        --yes|-y) YES=1 ;;
        --verbose|-v) VERBOSE=1 ;;
        --no-deps) WITH_DEPS=0 ;;
        --only-deps) ONLY_DEPS=1 ;;
        --no-pictures) WITH_PICTURES=0 ;;
        --no-system) WITH_SYSTEM=0 ;;
        --no-extras) WITH_EXTRAS=0 ;;
        --build-mango) BUILD_MANGO=1 ;;
        --with-angelos-overrides) WITH_OVERLAYS=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $arg" >&2; usage >&2; exit 2 ;;
    esac
done

STAMP=$(date +%Y%m%d-%H%M%S)
BACKUP_DIR="$HOME/.angelos-mangowc-backup-$STAMP"
BACKUP_USED=0
TMP_RUN=$(mktemp -d "${TMPDIR:-/tmp}/angelos-mangowc-install.XXXXXX")
trap 'rm -rf "$TMP_RUN"' EXIT HUP INT TERM

TOTAL_NEW=0
TOTAL_UPDATED=0
TOTAL_SAME=0
TOTAL_SKIP=0

SUDO=""
DISTRO="unknown"
DISTRO_LABEL="неизвестно"

say() { printf '%s\n' "$*"; }
warn() { printf '!! %s\n' "$*" >&2; }
section() { printf '\n==> %s\n' "$*"; }

detect_distro() {
    if command -v pacman >/dev/null 2>&1; then
        DISTRO="arch"
        DISTRO_LABEL="Arch / Arch-based (pacman)"
    elif command -v xbps-install >/dev/null 2>&1; then
        DISTRO="void"
        DISTRO_LABEL="Void Linux (xbps)"
    else
        DISTRO="unknown"
        DISTRO_LABEL="не распознан (нет pacman/xbps-install)"
    fi
}

strip_comments() {
    grep -vE '^[[:space:]]*(#|$)' "$1"
}

prepare_sudo() {
    if [ "$(id -u)" -eq 0 ]; then
        SUDO=""
        return 0
    fi
    if ! command -v sudo >/dev/null 2>&1; then
        warn "sudo не найден"
        return 1
    fi
    SUDO="sudo"
    if [ "$DRY_RUN" -eq 1 ]; then
        return 0
    fi
    if ! "$SUDO" -v; then
        warn "не удалось получить права sudo"
        return 1
    fi
    return 0
}

run_privileged() {
    if [ "$DRY_RUN" -eq 1 ]; then
        printf '  [dry-run]'
        [ -n "$SUDO" ] && printf ' %s' "$SUDO"
        printf ' %s\n' "$*"
        return 0
    fi
    if [ -n "$SUDO" ]; then
        "$SUDO" "$@"
    else
        "$@"
    fi
}

# ── deploy helpers ───────────────────────────────────────────────────────────

REPL_HOME=$(printf '%s' "$HOME" | sed 's/[&|\\]/\\&/g')

needs_path_fix() {
    [ "$HOME" != "/home/love" ] || return 1
    case "$1" in
        *.png|*.jpg|*.jpeg|*.gif|*.webp|*.svg|*.ttf|*.otf|*.otb|*.ttc|*.mp4|*.webm|*.pdf)
            return 1 ;;
    esac
    LC_ALL=C grep -q '/home/love' "$1" 2>/dev/null
}

backup_target() {
    target="$1"
    rel="$2"
    [ "$DRY_RUN" -eq 0 ] || return 0
    if [ "$BACKUP_USED" -eq 0 ]; then
        mkdir -p "$BACKUP_DIR"
        BACKUP_USED=1
    fi
    mkdir -p "$(dirname "$BACKUP_DIR/$rel")"
    cp -a "$target" "$BACKUP_DIR/$rel"
}

# deploy_one <src> <target> <relative-backup-path>
deploy_one() {
    src="$1"
    target="$2"
    rel="$3"

    if [ -L "$src" ]; then
        src_link=$(readlink "$src")
        if [ -L "$target" ] && [ "$(readlink "$target")" = "$src_link" ]; then
            TOTAL_SAME=$((TOTAL_SAME + 1))
            return 0
        fi
        existed=0
        if [ -e "$target" ] || [ -L "$target" ]; then
            existed=1
        fi
        if [ "$existed" -eq 1 ] && [ -d "$target" ] && [ ! -L "$target" ]; then
            warn "пропуск ~/$rel: на месте ссылки директория"
            TOTAL_SKIP=$((TOTAL_SKIP + 1))
            return 0
        fi
        if [ "$DRY_RUN" -eq 1 ]; then
            if [ "$existed" -eq 1 ]; then
                TOTAL_UPDATED=$((TOTAL_UPDATED + 1))
                [ "$VERBOSE" -eq 1 ] && say "  ~ ~/$rel"
            else
                TOTAL_NEW=$((TOTAL_NEW + 1))
                [ "$VERBOSE" -eq 1 ] && say "  + ~/$rel"
            fi
            return 0
        fi
        if [ "$existed" -eq 1 ]; then
            backup_target "$target" "$rel"
        fi
        mkdir -p "$(dirname "$target")"
        rm -f "$target"
        cp -a "$src" "$target"
        if [ "$existed" -eq 1 ]; then
            TOTAL_UPDATED=$((TOTAL_UPDATED + 1))
            [ "$VERBOSE" -eq 1 ] && say "  ~ ~/$rel"
        else
            TOTAL_NEW=$((TOTAL_NEW + 1))
            [ "$VERBOSE" -eq 1 ] && say "  + ~/$rel"
        fi
        return 0
    fi

    fix=0
    if needs_path_fix "$src"; then
        fix=1
    fi
    existed=0
    if [ -e "$target" ] || [ -L "$target" ]; then
        existed=1
    fi
    if [ "$existed" -eq 1 ] && [ -d "$target" ] && [ ! -L "$target" ]; then
        warn "пропуск ~/$rel: на месте файла директория"
        TOTAL_SKIP=$((TOTAL_SKIP + 1))
        return 0
    fi
    if [ "$existed" -eq 1 ] && [ -f "$target" ] && [ ! -L "$target" ]; then
        if [ "$fix" -eq 1 ]; then
            if sed "s|/home/love|$REPL_HOME|g" "$src" | cmp -s - "$target"; then
                TOTAL_SAME=$((TOTAL_SAME + 1))
                return 0
            fi
        else
            if cmp -s "$src" "$target"; then
                TOTAL_SAME=$((TOTAL_SAME + 1))
                return 0
            fi
        fi
    fi
    if [ "$DRY_RUN" -eq 1 ]; then
        if [ "$existed" -eq 1 ]; then
            TOTAL_UPDATED=$((TOTAL_UPDATED + 1))
            [ "$VERBOSE" -eq 1 ] && say "  ~ ~/$rel"
        else
            TOTAL_NEW=$((TOTAL_NEW + 1))
            [ "$VERBOSE" -eq 1 ] && say "  + ~/$rel"
        fi
        return 0
    fi
    if [ "$existed" -eq 1 ]; then
        backup_target "$target" "$rel"
    fi
    mkdir -p "$(dirname "$target")"
    if [ -L "$target" ]; then
        rm -f "$target"
    fi
    cp -a "$src" "$target"
    if [ "$fix" -eq 1 ]; then
        sed "s|/home/love|$REPL_HOME|g" "$src" > "$TMP_RUN/rewrite.tmp"
        cat "$TMP_RUN/rewrite.tmp" > "$target"
    fi
    if [ "$existed" -eq 1 ]; then
        TOTAL_UPDATED=$((TOTAL_UPDATED + 1))
        [ "$VERBOSE" -eq 1 ] && say "  ~ ~/$rel"
    else
        TOTAL_NEW=$((TOTAL_NEW + 1))
        [ "$VERBOSE" -eq 1 ] && say "  + ~/$rel"
    fi
    return 0
}

# deploy_tree <label> <src_root> <dest_root> <backup_prefix>
deploy_tree() {
    label="$1"
    src_root="$2"
    dest_root="$3"
    prefix="$4"
    if [ ! -d "$src_root" ]; then
        return 0
    fi
    find "$src_root" \( -type f -o -type l \) -print | sort > "$TMP_RUN/tree.list"
    n0_new=$TOTAL_NEW
    n0_upd=$TOTAL_UPDATED
    n0_same=$TOTAL_SAME
    n0_skip=$TOTAL_SKIP
    while IFS= read -r src; do
        [ -n "$src" ] || continue
        rel=${src#"$src_root"/}
        deploy_one "$src" "$dest_root/$rel" "$prefix$rel"
    done < "$TMP_RUN/tree.list"
    d_new=$((TOTAL_NEW - n0_new))
    d_upd=$((TOTAL_UPDATED - n0_upd))
    d_same=$((TOTAL_SAME - n0_same))
    d_skip=$((TOTAL_SKIP - n0_skip))
    extra=""
    if [ "$d_skip" -gt 0 ]; then
        extra=", $d_skip пропущено"
    fi
    say "  $label: $d_new новых, $d_upd обновлено, $d_same без изменений$extra"
}

# ── dependencies ─────────────────────────────────────────────────────────────

install_nvibrant() {
    if command -v python3 >/dev/null 2>&1 && python3 -c 'import nvibrant' >/dev/null 2>&1; then
        say "  nvibrant: уже установлен"
        return 0
    fi
    if [ "$DRY_RUN" -eq 1 ]; then
        say "  [dry-run] python3 -m pip install --user nvibrant (если модуля нет)"
        return 0
    fi
    if ! command -v python3 >/dev/null 2>&1; then
        warn "python3 не найден — nvibrant пропущен"
        return 0
    fi
    if ! python3 -m pip --version >/dev/null 2>&1; then
        warn "pip не найден — nvibrant пропущен (нужен python-pip / python3-pip)"
        return 0
    fi
    say "  nvibrant: ставлю python-пакет (--user)"
    if python3 -m pip install --user --break-system-packages -q nvibrant >/dev/null 2>&1 \
        || python3 -m pip install --user -q nvibrant >/dev/null 2>&1; then
        say "  nvibrant: установлен"
    else
        warn "не удалось поставить nvibrant — позже: python3 -m pip install --user --break-system-packages nvibrant"
    fi
}

install_deps() {
    section "Зависимости"
    if [ "$WITH_DEPS" -eq 0 ]; then
        say "  пропущено (--no-deps)"
        return 0
    fi

    case "$DISTRO" in
        arch)
            list_file="$REPO_DIR/packages/arch.txt"
            pkg_count=$(strip_comments "$list_file" | wc -l | tr -d ' ')
            say "  Arch: $pkg_count пакетов из packages/arch.txt"
            if [ "$DRY_RUN" -eq 1 ]; then
                say "  [dry-run] pacman -S --needed <$pkg_count пакетов из packages/arch.txt>"
                install_nvibrant
                return 0
            fi
            if ! prepare_sudo; then
                warn "пропускаю установку пакетов (нужен sudo)"
                return 0
            fi
            pkgs=$(strip_comments "$list_file" | tr '\n' ' ')
            if [ "$YES" -eq 1 ]; then
                if run_privileged pacman -S --needed --noconfirm $pkgs; then
                    say "  пакеты установлены/проверены"
                else
                    warn "pacman завершился с ошибкой — проверьте вывод выше"
                fi
            else
                if run_privileged pacman -S --needed $pkgs; then
                    say "  пакеты установлены/проверены"
                else
                    warn "pacman завершился с ошибкой — проверьте вывод выше"
                fi
            fi
            ;;
        void)
            list_file="$REPO_DIR/packages/void.txt"
            pkg_count=$(strip_comments "$list_file" | wc -l | tr -d ' ')
            say "  Void: $pkg_count пакетов из packages/void.txt"
            if [ "$DRY_RUN" -eq 1 ]; then
                say "  [dry-run] xbps-install -Sy <$pkg_count пакетов из packages/void.txt>"
                install_nvibrant
                return 0
            fi
            if ! prepare_sudo; then
                warn "пропускаю установку пакетов (нужен sudo)"
                return 0
            fi
            pkgs=$(strip_comments "$list_file" | tr '\n' ' ')
            if [ "$YES" -eq 1 ]; then
                if run_privileged xbps-install -Sy -y $pkgs; then
                    say "  пакеты установлены/проверены"
                else
                    warn "xbps-install завершился с ошибкой — проверьте вывод выше"
                fi
            else
                if run_privileged xbps-install -Sy $pkgs; then
                    say "  пакеты установлены/проверены"
                else
                    warn "xbps-install завершился с ошибкой — проверьте вывод выше"
                fi
            fi
            ;;
        *)
            warn "дистрибутив не распознан — установите пакеты вручную по packages/arch.txt или packages/void.txt"
            ;;
    esac
    install_nvibrant
}

# ── extras ───────────────────────────────────────────────────────────────────

ldd_ok() {
    if ! command -v ldd >/dev/null 2>&1; then
        return 1
    fi
    out=$(ldd "$1" 2>&1) || return 1
    case "$out" in
        *"not found"*) return 1 ;;
    esac
    return 0
}

install_extras() {
    section "Дополнительные бинарники"

    if [ "$WITH_EXTRAS" -eq 0 ] && [ "$BUILD_MANGO" -eq 0 ]; then
        say "  пропущено (--no-extras)"
        return 0
    fi

    if [ "$WITH_EXTRAS" -eq 1 ]; then
        if command -v mpvpaper >/dev/null 2>&1; then
            say "  mpvpaper: системный ($(command -v mpvpaper))"
        elif [ -f "$REPO_DIR/extras/mpvpaper/mpvpaper" ] \
            && ldd_ok "$REPO_DIR/extras/mpvpaper/mpvpaper" \
            && ldd_ok "$REPO_DIR/extras/mpvpaper/mpvpaper-holder"; then
            deploy_one "$REPO_DIR/extras/mpvpaper/mpvpaper" "$HOME/.local/bin/mpvpaper" ".local/bin/mpvpaper"
            deploy_one "$REPO_DIR/extras/mpvpaper/mpvpaper-holder" "$HOME/.local/bin/mpvpaper-holder" ".local/bin/mpvpaper-holder"
            say "  mpvpaper: бинарники из extras/mpvpaper → ~/.local/bin"
        else
            warn "mpvpaper не найден и бинарники из extras не подходят по библиотекам — поставьте пакет mpvpaper или соберите: https://github.com/GhostNaN/mpvpaper"
        fi
    fi

    if [ "$BUILD_MANGO" -eq 1 ]; then
        if [ "$DRY_RUN" -eq 1 ]; then
            say "  [dry-run] sh mango-floatbar/build.sh"
        else
            say "  mango-floatbar: сборка из исходников (mango-floatbar/build.sh)"
            if sh "$REPO_DIR/mango-floatbar/build.sh"; then
                :
            else
                warn "сборка mango-floatbar не удалась — останется системный mango"
            fi
        fi
    elif [ "$WITH_EXTRAS" -eq 1 ] && [ -f "$REPO_DIR/extras/mango-floatbar/mango" ] \
        && ldd_ok "$REPO_DIR/extras/mango-floatbar/mango"; then
        deploy_one "$REPO_DIR/extras/mango-floatbar/mango" "$HOME/.local/lib/mango-floatbar/mango" ".local/lib/mango-floatbar/mango"
        ln -sfn ../lib/mango-floatbar/mango "$TMP_RUN/mango-link"
        deploy_one "$TMP_RUN/mango-link" "$HOME/.local/bin/mango" ".local/bin/mango"
        say "  mango-floatbar: готовый бинарник → ~/.local/lib/mango-floatbar/mango (+ симлинк ~/.local/bin/mango)"
    elif [ "$WITH_EXTRAS" -eq 1 ]; then
        say "  mango-floatbar: готовый бинарник не подходит по библиотекам — будет системный mango; для патча: sh mango-floatbar/build.sh"
    fi
}

# ── SDDM ─────────────────────────────────────────────────────────────────────

install_sddm() {
    section "SDDM: тема angelos"
    if [ "$WITH_SYSTEM" -eq 0 ]; then
        say "  пропущено (--no-system)"
        return 0
    fi
    theme_src="$REPO_DIR/system/sddm/themes/angelos"
    conf_src="$REPO_DIR/system/sddm/zz-angelos.conf"
    if [ ! -d "$theme_src" ] || [ ! -f "$conf_src" ]; then
        warn "в репозитории нет system/sddm — пропускаю"
        return 0
    fi
    if ! prepare_sudo; then
        warn "пропускаю установку SDDM (нужен sudo)"
        return 0
    fi
    theme_dst=/usr/share/sddm/themes/angelos
    conf_dst=/etc/sddm.conf.d/zz-angelos.conf

    if [ "$DRY_RUN" -eq 1 ]; then
        say "  [dry-run] ${SUDO:+$SUDO }rm -rf $theme_dst && cp -a system/sddm/themes/angelos $theme_dst"
        if [ -e "$conf_dst" ] && ! cmp -s "$conf_src" "$conf_dst" 2>/dev/null; then
            say "  [dry-run] бэкап $conf_dst → $conf_dst.bak-$STAMP"
        fi
        say "  [dry-run] ${SUDO:+$SUDO }install -Dm644 system/sddm/zz-angelos.conf $conf_dst"
    else
        if [ -e "$conf_dst" ] && ! cmp -s "$conf_src" "$conf_dst" 2>/dev/null; then
            run_privileged cp -a "$conf_dst" "$conf_dst.bak-$STAMP"
            say "  старый конфиг SDDM сохранён: $conf_dst.bak-$STAMP"
        fi
        run_privileged mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
        run_privileged rm -rf "$theme_dst"
        run_privileged cp -a "$theme_src" "$theme_dst"
        run_privileged chown -R root:root "$theme_dst"
        run_privileged install -m 0644 "$conf_src" "$conf_dst"
        say "  тема:   $theme_dst"
        say "  конфиг: $conf_dst"
    fi

    if [ ! -d /usr/share/icons/capitaine-cursors ]; then
        warn "курсор capitaine-cursors не найден в /usr/share/icons — SDDM возьмёт курсор по умолчанию (в Void пакета нет)"
    fi
}

# ── main ─────────────────────────────────────────────────────────────────────

detect_distro

say "Angel OS on MangoWC Custom — установка"
say "  репозиторий: $REPO_DIR"
say "  HOME:        $HOME"
say "  система:     $DISTRO_LABEL"
if [ "$DRY_RUN" -eq 1 ]; then
    say "  режим:       dry-run (ничего не записывается)"
fi

if [ "$WITH_DEPS" -eq 1 ] || [ "$ONLY_DEPS" -eq 1 ]; then
    install_deps
else
    section "Зависимости"
    say "  пропущено (--no-deps)"
fi

if [ "$ONLY_DEPS" -eq 1 ]; then
    say ""
    say "==> зависимости установлены (--only-deps); конфиги не трогал"
    exit 0
fi

section "Конфиги → ~"
deploy_tree "home/" "$REPO_DIR/home" "$HOME" ""

if [ "$WITH_PICTURES" -eq 1 ]; then
    section "Обои → ~/Pictures"
    deploy_tree "pictures/" "$REPO_DIR/pictures" "$HOME/Pictures" "Pictures/"
else
    section "Обои"
    say "  пропущено (--no-pictures)"
fi

if [ "$WITH_OVERLAYS" -eq 1 ]; then
    section "Правки AngelOS (overlay)"
    if [ -d "$HOME/.config/quickshell/angelos" ]; then
        deploy_tree "angelos-overrides/" "$REPO_DIR/angelos-overrides/quickshell" "$HOME/.config/quickshell" ".config/quickshell/"
    else
        warn "~/.config/quickshell/angelos не найден — сначала установите AngelOS-Dotfiles; overlay пропущен"
    fi
fi

install_extras

section "Кэши"
if command -v fc-cache >/dev/null 2>&1; then
    if [ "$DRY_RUN" -eq 1 ]; then
        say "  [dry-run] fc-cache -f ~/.local/share/fonts ~/.fonts"
    else
        fc-cache -f "$HOME/.local/share/fonts" "$HOME/.fonts" >/dev/null 2>&1 || true
        say "  шрифты: fc-cache обновлён"
    fi
else
    say "  fc-cache не найден — пропускаю"
fi

install_sddm

section "Готово"
extra=""
if [ "$TOTAL_SKIP" -gt 0 ]; then
    extra=", пропущено: $TOTAL_SKIP"
fi
say "  файлы: новых $TOTAL_NEW, обновлено $TOTAL_UPDATED, без изменений $TOTAL_SAME$extra"
if [ "$BACKUP_USED" -eq 1 ]; then
    say "  бэкап заменённых файлов: $BACKUP_DIR"
elif [ "$DRY_RUN" -eq 1 ]; then
    say "  бэкап (если файлы будут заменены): $BACKUP_DIR"
else
    say "  существующие файлы не менялись — бэкап не понадобился"
fi

say ""
say "Дальше:"
if ! command -v noctalia >/dev/null 2>&1; then
    if [ "$DISTRO" = "void" ]; then
        say "  * Noctalia не найдена в PATH: на Void её нужно собрать из исходников"
        say "    (noctalia-v5.8.0.tar.gz — это исходники, см. BUILDING.md в релизе v5.8.0)"
    else
        say "  * Noctalia не найдена в PATH: sudo pacman -S noctalia (Arch extra)"
    fi
fi
if [ ! -e "$HOME/.local/lib/mango-floatbar/mango" ] && ! command -v mango >/dev/null 2>&1; then
    say "  * MangoWC не найден: Void — sudo xbps-install mangowc; Arch — mangowm или sh mango-floatbar/build.sh"
fi
if [ ! -d "$HOME/.config/quickshell/angelos" ]; then
    say "  * База AngelOS не установлена: https://github.com/MixaDoDs/AngelOS-Dotfiles"
    say "    затем: sh install.sh --with-angelos-overrides"
fi
case "$DISTRO" in
    arch)
        say "  * сервисы (systemd): sudo systemctl enable --now sddm NetworkManager bluetooth"
        ;;
    void)
        say "  * сервисы (runit): sudo ln -s /etc/sv/{dbus,elogind,polkitd,NetworkManager,sddm,bluetoothd,seatd} /var/service/"
        ;;
esac
say "  * перелогиньтесь и выберите сессию Mango в SDDM"
