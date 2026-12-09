function __fish_helix_replace_with_register --argument-names reg --description 'Helix: replace selection or char with register content (R)'
    set -g __fish_helix_count
    if test -z "$reg"
        set reg (__fish_helix_consume_register)
    else
        set -e __fish_helix_register
        set -e __fish_helix_prev_mode
    end

    if test "$reg" = '_'
        return
    end

    set -l text (__fish_helix_get_register "$reg" | string collect)
    if test -z "$text"
        return
    end

    set -l buf "$(commandline -b)"
    set -l pos (commandline -C)
    set -l len 1

    if commandline --selection-start >/dev/null 2>&1
        set -l start (commandline --selection-start)
        set -l end (commandline --selection-end)
        set -l min_pos (math "min($start, $end)")
        set -l max_pos (math "max($start, $end)")
        set len (math "$max_pos - $min_pos")
        if test $len -le 0
            set len 1
        end
        set pos $min_pos
        commandline -f end-selection
    end

    set -l prefix ""
    if test $pos -gt 0
        set prefix (__fish_helix_substr "$buf" 1 $pos | string collect -N)
    end
    set -l suffix (__fish_helix_substr "$buf" (math $pos + $len + 1) | string collect -N)

    set -l new_buf "$prefix$text$suffix"
    commandline -r -- "$new_buf"
    commandline -C (math "$pos + (string length -- \"$text\")")
    set fish_bind_mode default
    commandline -f repaint-mode
end

function __fish_helix_replace_with_yanked --argument-names reg --description 'Helix: replace selection or char with yanked text (R)'
    __fish_helix_replace_with_register "$reg"
end
