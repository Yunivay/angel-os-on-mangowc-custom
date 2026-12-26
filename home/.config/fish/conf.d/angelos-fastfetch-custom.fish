# Angel OS Custom: приветствие терминала по выбранному режиму
# (Настройки → Fastfetch; ~/.config/angelos-custom/settings.conf).
#   1 — дефолтный AngelOS fastfetch (config.angelos.jsonc)
#   2 — pfetch
#   3 — свой fastfetch пользователя (его ~/.config/fastfetch/config.jsonc не меняется)
status is-interactive; or return

function angelos-fastfetch-mode --description 'Angel OS Custom: текущий режим fastfetch (1/2/3)'
    set -l cfg (set -q XDG_CONFIG_HOME; and echo $XDG_CONFIG_HOME; or echo $HOME/.config)
    set -l settings $cfg/angelos-custom/settings.conf
    set -l mode 1
    if test -f $settings
        set -l val (string match -r '^[ \t]*FASTFETCH_MODE[ \t]*=[ \t]*([123])[ \t]*$' < $settings)
        if test (count $val) -ge 2
            set mode $val[2]
        end
    end
    echo $mode
end

function angelos-greeting --description 'Angel OS Custom: приветствие терминала (fastfetch / pfetch)'
    set -l cfg (set -q XDG_CONFIG_HOME; and echo $XDG_CONFIG_HOME; or echo $HOME/.config)
    set -l mode (angelos-fastfetch-mode)
    switch $mode
        case 1
            set -l conf $cfg/fastfetch/config.angelos.jsonc
            if type -q fastfetch
                if test -f $conf
                    command fastfetch --config $conf
                else
                    command fastfetch
                end
                return
            end
        case 2
            if type -q pfetch
                pfetch
                return
            end
        case 3
            if functions -q fastfetch
                fastfetch
                return
            else if type -q fastfetch
                command fastfetch
                return
            end
    end
    # запасной вариант, если выбранного инструмента нет
    if type -q fastfetch
        command fastfetch
    else if type -q pfetch
        pfetch
    end
end
