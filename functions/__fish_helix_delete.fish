function __fish_helix_delete --argument-names reg --description 'Helix: delete selection or char under cursor (d)'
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
        __fish_helix_delete_noyank default
    else
        if commandline --selection-start >/dev/null 2>&1
            commandline -f kill-selection end-selection repaint-mode
        else
            commandline -f delete-char repaint-mode
        end
    end

    set fish_bind_mode default
end

function __fish_helix_delete_noyank --argument-names target_mode --description 'Helix: delete selection without yanking (Alt-d)'
    set -g __fish_helix_count
    if test -z "$target_mode"
        set target_mode default
    end

    if commandline --selection-start >/dev/null 2>&1
        set -l buf "$(commandline -b)"
        set -l buf_len (string length -- "$buf")
        set -l start (commandline --selection-start)
        set -l end (commandline --selection-end)
        set -l min_pos (math "min($start, $end)")
        set -l max_pos (math "max($start, $end)")
        set -l len (math "$max_pos - $min_pos")
        if test $len -le 0
            set len 1
        end

        set -l prefix ""
        if test $min_pos -gt 0
            set prefix (__fish_helix_substr "$buf" 1 $min_pos | string collect -N)
        end
        set -l suffix ""
        if test (math $min_pos + $len) -lt $buf_len
            set suffix (__fish_helix_substr "$buf" (math $min_pos + $len + 1) | string collect -N)
        end

        set -l new_buf "$prefix$suffix"
        set -l new_len (string length -- "$new_buf")
        set -l new_cursor $min_pos
        if test "$target_mode" != insert -a $new_len -gt 0 -a $new_cursor -ge $new_len
            set new_cursor (math $new_len - 1)
        end

        set fish_bind_mode $target_mode
        commandline -f end-selection
        commandline -r -- "$new_buf"
        commandline -C $new_cursor
        commandline -f repaint-mode
    else
        set fish_bind_mode $target_mode
        commandline -f delete-char repaint-mode
    end
end
