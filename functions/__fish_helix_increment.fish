function __fish_helix_increment --argument-names step --description 'Helix: increment or decrement integer under/after cursor (Ctrl-a / Ctrl-x)'
    set -l count (__fish_helix_consume_count)
    if test -z "$step"
        set step 1
    end
    set -l delta (math "$step * $count")

    set -l buf "$(commandline -b)"
    set -l buf_len (string length -- "$buf")
    if test $buf_len -eq 0
        return
    end

    set -l pos (commandline -C)
    if test $pos -ge $buf_len
        set pos (math "$buf_len - 1")
    end

    # Find current line using string split to avoid command-substitution newline splitting
    set -l lines (string split \n -- "$buf")
    set -l line_start 0
    set -l line_str ""
    for l in $lines
        set -l l_len (string length -- "$l")
        if test $pos -le (math "$line_start + $l_len")
            set line_str "$l"
            break
        end
        set line_start (math "$line_start + $l_len + 1")
    end

    set -l line_len (string length -- "$line_str")
    if test $line_len -eq 0
        return
    end
    set -l rel_pos (math "$pos - $line_start")
    if test $rel_pos -ge $line_len
        return
    end

    set -l cur_ch (string sub -s (math "$rel_pos + 1") -l 1 -- "$line_str")
    set -l num_start -1
    set -l num_end -1

    if string match -qr '^[0-9]$' -- "$cur_ch"
        set num_start $rel_pos
        while test $num_start -gt 0
            set -l pch (string sub -s $num_start -l 1 -- "$line_str")
            if not string match -qr '^[0-9]$' -- "$pch"
                break
            end
            set num_start (math "$num_start - 1")
        end
        if test $num_start -gt 0
            set -l sign_ch (string sub -s $num_start -l 1 -- "$line_str")
            if test "$sign_ch" = '-'
                set num_start (math "$num_start - 1")
            end
        end
        set num_end $rel_pos
        while test (math "$num_end + 1") -lt $line_len
            set -l nch (string sub -s (math "$num_end + 2") -l 1 -- "$line_str")
            if not string match -qr '^[0-9]$' -- "$nch"
                break
            end
            set num_end (math "$num_end + 1")
        end
    else if test "$cur_ch" = '-' -a (math "$rel_pos + 1") -lt $line_len
        set -l next_ch (string sub -s (math "$rel_pos + 2") -l 1 -- "$line_str")
        if string match -qr '^[0-9]$' -- "$next_ch"
            set num_start $rel_pos
            set num_end (math "$rel_pos + 1")
            while test (math "$num_end + 1") -lt $line_len
                set -l nch (string sub -s (math "$num_end + 2") -l 1 -- "$line_str")
                if not string match -qr '^[0-9]$' -- "$nch"
                    break
                end
                set num_end (math "$num_end + 1")
            end
        end
    end

    if test $num_start -lt 0
        set -l tail (string sub -s (math "$rel_pos + 1") -- "$line_str")
        set -l m (string match -r -n -- '-?[0-9]+' "$tail")
        if test (count $m) -eq 0
            return
        end
        set -l parts (string split ' ' -- $m)
        set num_start (math "$rel_pos + $parts[1] - 1")
        set num_end (math "$num_start + $parts[2] - 1")
    end

    set -l abs_start (math "$line_start + $num_start")
    set -l abs_end (math "$line_start + $num_end")
    set -l num_len (math "$abs_end - $abs_start + 1")
    set -l num_str (__fish_helix_substr "$buf" (math "$abs_start + 1") $num_len | string collect -N)
    set -l new_num (math "$num_str + $delta")
    set -l new_len (string length -- "$new_num")

    set -l prefix ""
    if test $abs_start -gt 0
        set prefix (__fish_helix_substr "$buf" 1 $abs_start | string collect -N)
    end
    set -l suffix ""
    if test (math "$abs_end + 1") -lt $buf_len
        set suffix (__fish_helix_substr "$buf" (math "$abs_end + 2") | string collect -N)
    end

    set -l new_buf "$prefix$new_num$suffix"
    commandline -f end-selection
    commandline -r -- "$new_buf"
    commandline -C (math "$abs_start + $new_len - 1")
    set fish_bind_mode default
    commandline -f repaint-mode
end
