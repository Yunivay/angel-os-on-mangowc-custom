# fish, the way angelOS's screenshots show it: the pure prompt, fastfetch/pfetch as the greeting,
# eza for ls, done and autopair. On CachyOS one package brings it all (cachyos-fish-config);
# elsewhere the fallback below gives the same look with what packages/fish.txt installed.
# Change it as you like: updates merge the author's changes in, and where you both changed
# the same lines yours stay. Or put your lines in ~/.config/fish/user.fish (read last,
# never touched).
# angelOS's own bits live in conf.d/angelos-tools.fish.

if test -f /usr/share/cachyos-fish-config/cachyos-config.fish
    source /usr/share/cachyos-fish-config/cachyos-config.fish
else if status is-interactive
    # приветствие задаётся ниже (Angel OS Custom: режимы fastfetch/pfetch)
    if type -q eza
        alias ls 'eza -al --color=always --group-directories-first --icons=always'
        alias la 'eza -a --color=always --group-directories-first --icons=always'
        alias ll 'eza -l --color=always --group-directories-first --icons=always'
        alias lt 'eza -aT --color=always --group-directories-first --icons=always'
    end
    # man pages through bat, as on CachyOS
    type -q bat; and set -x MANPAGER "sh -c 'col -bx | bat -l man -p'"
end

# Angel OS Custom: приветствие в терминале по выбранному режиму (Настройки → Fastfetch)
if status is-interactive
    function fish_greeting
        if functions -q angelos-greeting
            angelos-greeting
        else if type -q fastfetch
            fastfetch
        else if type -q pfetch
            pfetch
        end
    end
end

# the author's: n = nvim, the angelOS tools in ~/.local/bin first
alias n nvim
fish_add_path -g ~/.local/bin

# yours: never overwritten
test -f ~/.config/fish/user.fish; and source ~/.config/fish/user.fish
