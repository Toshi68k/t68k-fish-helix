function __fish_helix_change --argument-names reg --description 'Helix: change selection or char under cursor (c)'
    set -g __fish_helix_count
    if test -z "$reg"
        set reg (__fish_helix_consume_register)
    else
        set -e __fish_helix_register
        set -e __fish_helix_prev_mode
    end

    set -l buf "$(commandline -b)"
    set -l buf_len (string length -- "$buf")
    set -l text ""
    if commandline --selection-start >/dev/null 2>&1
        set -l sel_start (commandline --selection-start)
        set -l sel_end (commandline --selection-end)
        set -l min_pos (math "min($sel_start, $sel_end)")
        set -l max_pos (math "max($sel_start, $sel_end)")
        set -l sel_len (math "$max_pos - $min_pos")
        if test $sel_len -le 0
            set sel_len 1
        end
        if test $buf_len -gt 0 -a $min_pos -lt $buf_len
            set text (__fish_helix_substr "$buf" (math $min_pos + 1) $sel_len | string collect -N)
        end
    else
        set -l pos (commandline -C)
        if test $buf_len -gt 0 -a $pos -lt $buf_len
            set text (__fish_helix_substr "$buf" (math $pos + 1) 1 | string collect -N)
        end
    end

    if test -n "$text"
        __fish_helix_set_register "$reg" "$text"
    end

    if test "$reg" = '_' -o "$reg" = '+' -o "$reg" = '*' -o (string match -qr '^[a-zA-Z0-9]' -- "$reg")
        __fish_helix_delete_noyank insert
    else
        set fish_bind_mode insert
        if commandline --selection-start >/dev/null 2>&1
            commandline -f kill-selection end-selection repaint-mode
        else
            commandline -f delete-char repaint-mode
        end
    end
end

function __fish_helix_change_noyank --description 'Helix: change without yanking (Alt-c)'
    __fish_helix_delete_noyank insert
end
