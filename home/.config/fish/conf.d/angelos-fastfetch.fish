# angelOS: fastfetch's picture moves for a moment when it greets a new terminal
# (Settings → System → fastfetch → Animation: scripts/fastfetch_anim.py). Written by
# scripts/fastfetch_style.py; without angelos-anim.json fastfetch is plain.
status is-interactive; or return
function fastfetch --wraps fastfetch --description 'fastfetch (angelOS: its picture moves for a moment)'
    set -l conf
    set -l spec (set -q XDG_CONFIG_HOME; and echo $XDG_CONFIG_HOME; or echo $HOME/.config)/fastfetch/angelos-anim.json
    set -l term (set -q XDG_DATA_HOME; and echo $XDG_DATA_HOME; or echo $HOME/.local/share)/angelos/terminal
    # in hell: the circle's fastfetch (scripts/terminal-hell.py)
    if test -f $term/realm; and test (string trim < $term/realm) = hell; and test -f $term/fastfetch.jsonc
        set conf --config $term/fastfetch.jsonc
        set spec $term/fastfetch-anim.json
    end
    if test (count $argv) -eq 0; and test -f $spec; and test -f /home/love/.config/quickshell/angelos/scripts/fastfetch_anim.py; and isatty stdin; and isatty stdout
        command fastfetch $conf --pipe false | python3 /home/love/.config/quickshell/angelos/scripts/fastfetch_anim.py $spec
    else
        command fastfetch $conf $argv
    end
end
