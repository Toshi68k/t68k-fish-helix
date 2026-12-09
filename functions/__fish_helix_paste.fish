# Paste functions for Helix keybindings (p / P)

function __fish_helix_paste_after --argument-names reg --description 'Helix: paste register contents after cursor (p)'
    if test -z "$reg"
        set reg (__fish_helix_consume_register)
    else
        set -e __fish_helix_register
        set -e __fish_helix_prev_mode
    end
    set -l count (__fish_helix_consume_count)

    if test "$reg" = '_'
        return
    end

    set -l text (__fish_helix_get_register "$reg" | string collect)

    # If default register and text is empty, fall back to Fish kill-ring top
    if test "$reg" = '"' -a -z "$text"; and set -q fish_killring[1]
        set text "$fish_killring[1]"
    end

    if test -z "$text"
        return
    end

    if test $count -gt 1
        set text (for i in (seq $count); printf '%s' "$text"; end | string collect -N)
    end

    set -l buf "$(commandline -b)"
    set -l buf_len (string length -- "$buf")
    set -l text_len (string length -- "$text")

    set -l insert_pos (commandline -C)
    if commandline --selection-start >/dev/null 2>&1
        set -l sel_start (commandline --selection-start)
        set -l sel_end (commandline --selection-end)
        set -l min_pos (math "min($sel_start, $sel_end)")
        set -l max_pos (math "max($sel_start, $sel_end)")
        set insert_pos $max_pos
        if test $max_pos -eq $min_pos -a $buf_len -gt 0
            set insert_pos (math "min($buf_len, $min_pos + 1)")
        else if test "$fish_cursor_selection_mode" = exclusive -a $insert_pos -lt $buf_len
            set insert_pos (math "$insert_pos + 1")
        end
        if test $insert_pos -gt $buf_len
            set insert_pos $buf_len
        end
        commandline -f end-selection
    else if test $buf_len -gt 0
        set insert_pos (math "min($buf_len, $insert_pos + 1)")
    end

    set -l prefix ""
    if test $insert_pos -gt 0
        set prefix (__fish_helix_substr "$buf" 1 $insert_pos | string collect -N)
    end
    set -l suffix ""
    if test $insert_pos -lt $buf_len
        set suffix (__fish_helix_substr "$buf" (math $insert_pos + 1) | string collect -N)
    end

    set -l new_buf "$prefix$text$suffix"
    commandline -r -- "$new_buf"
    commandline -C (math "max(0, $insert_pos + $text_len - 1)")
    set fish_bind_mode default
    commandline -f repaint-mode
end

function __fish_helix_paste_before --argument-names reg --description 'Helix: paste register contents before cursor (P)'
    if test -z "$reg"
        set reg (__fish_helix_consume_register)
    else
        set -e __fish_helix_register
        set -e __fish_helix_prev_mode
    end
    set -l count (__fish_helix_consume_count)

    if test "$reg" = '_'
        return
    end

    set -l text (__fish_helix_get_register "$reg" | string collect)

    # If default register and text is empty, fall back to Fish kill-ring top
    if test "$reg" = '"' -a -z "$text"; and set -q fish_killring[1]
        set text "$fish_killring[1]"
    end

    if test -z "$text"
        return
    end

    if test $count -gt 1
        set text (for i in (seq $count); printf '%s' "$text"; end | string collect -N)
    end

    set -l buf "$(commandline -b)"
    set -l buf_len (string length -- "$buf")
    set -l text_len (string length -- "$text")

    set -l insert_pos (commandline -C)
    if commandline --selection-start >/dev/null 2>&1
        set -l sel_start (commandline --selection-start)
        set -l sel_end (commandline --selection-end)
        set insert_pos (math "min($sel_start, $sel_end)")
        commandline -f end-selection
    end

    set -l prefix ""
    if test $insert_pos -gt 0
        set prefix (__fish_helix_substr "$buf" 1 $insert_pos | string collect -N)
    end
    set -l suffix ""
    if test $insert_pos -lt $buf_len
        set suffix (__fish_helix_substr "$buf" (math $insert_pos + 1) | string collect -N)
    end

    set -l new_buf "$prefix$text$suffix"
    commandline -r -- "$new_buf"
    commandline -C (math "max(0, $insert_pos + $text_len - 1)")
    set fish_bind_mode default
    commandline -f repaint-mode
end
