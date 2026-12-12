function __fish_helix_indent --description 'Helix: indent line or selection (>)'
    set -l count (__fish_helix_consume_count)
    set -l indent_spaces (string repeat -n $count -- "    ")
    set -l indent_len (string length -- "$indent_spaces")

    set -l buf "$(commandline -b)"
    set -l lines (string split \n -- "$buf")
    set -l num_lines (count $lines)
    if test $num_lines -eq 0
        return
    end

    set -l is_selected 0
    set -l start_line 1
    set -l end_line 1
    set -l orig_cursor (commandline -C)

    set -l line_starts
    set -l line_ends
    set -l cur_pos 0
    for i in (seq $num_lines)
        set -a line_starts $cur_pos
        set -l line_len (string length -- "$lines[$i]")
        set -l end_pos (math "$cur_pos + $line_len")
        set -a line_ends $end_pos
        set cur_pos (math "$end_pos + 1")
    end

    set -l min_pos 0
    set -l max_pos 0

    if commandline --selection-start >/dev/null 2>&1
        set is_selected 1
        set -l sel_start (commandline --selection-start)
        set -l sel_end (commandline --selection-end)
        set min_pos (math "min($sel_start, $sel_end)")
        set max_pos (math "max($sel_start, $sel_end)")
        set -l last_pos $max_pos
        if test "$fish_cursor_selection_mode" != exclusive -a $max_pos -gt $min_pos
            set last_pos (math "$max_pos - 1")
        end

        for i in (seq $num_lines)
            if test $min_pos -ge $line_starts[$i]
                set start_line $i
            end
            if test $last_pos -ge $line_starts[$i]
                set end_line $i
            end
        end

        if test "$fish_cursor_selection_mode" = exclusive -a $end_line -gt $start_line -a $max_pos -eq $line_starts[$end_line]
            set end_line (math "$end_line - 1")
        end
    else
        set start_line (commandline -L)
        if test -z "$start_line" -o $start_line -lt 1
            set start_line 1
        end
        if test $start_line -gt $num_lines
            set start_line $num_lines
        end
        set end_line $start_line
    end

    for i in (seq $start_line $end_line)
        set lines[$i] "$indent_spaces$lines[$i]"
    end

    set -l new_buf "$(string join \n -- $lines)"
    commandline -r -- "$new_buf"

    if test $is_selected -eq 1
        set -l num_indented (math "$end_line - $start_line + 1")
        set -l total_added (math "$num_indented * $indent_len")
        set -l new_min $min_pos
        if test $min_pos -gt $line_starts[$start_line]
            set new_min (math "$min_pos + $indent_len")
        end
        set -l last_pos $max_pos
        if test "$fish_cursor_selection_mode" != exclusive -a $max_pos -gt $min_pos
            set last_pos (math "$max_pos - 1")
        end
        set -l new_last (math "$last_pos + $total_added")

        commandline -f end-selection
        commandline -C $new_min
        commandline -f begin-selection
        commandline -C $new_last
        set fish_bind_mode default
    else
        commandline -C (math "$orig_cursor + $indent_len")
        set fish_bind_mode default
    end

    commandline -f repaint-mode
end

function __fish_helix_unindent --description 'Helix: unindent line or selection (<)'
    set -l count (__fish_helix_consume_count)
    set -l buf "$(commandline -b)"
    set -l lines (string split \n -- "$buf")
    set -l num_lines (count $lines)
    if test $num_lines -eq 0
        return
    end

    set -l is_selected 0
    set -l start_line 1
    set -l end_line 1
    set -l orig_cursor (commandline -C)

    set -l line_starts
    set -l line_ends
    set -l cur_pos 0
    for i in (seq $num_lines)
        set -a line_starts $cur_pos
        set -l line_len (string length -- "$lines[$i]")
        set -l end_pos (math "$cur_pos + $line_len")
        set -a line_ends $end_pos
        set cur_pos (math "$end_pos + 1")
    end

    set -l min_pos 0
    set -l max_pos 0

    if commandline --selection-start >/dev/null 2>&1
        set is_selected 1
        set -l sel_start (commandline --selection-start)
        set -l sel_end (commandline --selection-end)
        set min_pos (math "min($sel_start, $sel_end)")
        set max_pos (math "max($sel_start, $sel_end)")
        set -l last_pos $max_pos
        if test "$fish_cursor_selection_mode" != exclusive -a $max_pos -gt $min_pos
            set last_pos (math "$max_pos - 1")
        end

        for i in (seq $num_lines)
            if test $min_pos -ge $line_starts[$i]
                set start_line $i
            end
            if test $last_pos -ge $line_starts[$i]
                set end_line $i
            end
        end

        if test "$fish_cursor_selection_mode" = exclusive -a $end_line -gt $start_line -a $max_pos -eq $line_starts[$end_line]
            set end_line (math "$end_line - 1")
        end
    else
        set start_line (commandline -L)
        if test -z "$start_line" -o $start_line -lt 1
            set start_line 1
        end
        if test $start_line -gt $num_lines
            set start_line $num_lines
        end
        set end_line $start_line
    end

    set -l total_removed 0
    set -l start_line_removed 0

    for i in (seq $start_line $end_line)
        set -l cur_line "$lines[$i]"
        set -l new_line "$cur_line"
        set -l line_removed 0
        for c in (seq $count)
            set -l before_len (string length -- "$new_line")
            set new_line (string replace -r '^ {1,4}|^\t' '' -- "$new_line")
            set -l after_len (string length -- "$new_line")
            set line_removed (math "$line_removed + $before_len - $after_len")
        end
        set lines[$i] "$new_line"
        set total_removed (math "$total_removed + $line_removed")
        if test $i -eq $start_line
            set start_line_removed $line_removed
        end
    end

    set -l new_buf "$(string join \n -- $lines)"
    set -l new_len (string length -- "$new_buf")
    commandline -r -- "$new_buf"

    if test $new_len -eq 0
        commandline -f end-selection
        commandline -C 0
        set fish_bind_mode default
        commandline -f repaint-mode
        return
    end

    if test $is_selected -eq 1
        set -l new_min $min_pos
        if test $min_pos -gt $line_starts[$start_line]
            set new_min (math "max($line_starts[$start_line], $min_pos - $start_line_removed)")
        end
        set -l last_pos $max_pos
        if test "$fish_cursor_selection_mode" != exclusive -a $max_pos -gt $min_pos
            set last_pos (math "$max_pos - 1")
        end
        set -l new_last (math "max($new_min, $last_pos - $total_removed)")
        if test "$fish_cursor_selection_mode" != exclusive -a $new_last -ge $new_len
            set new_last (math "$new_len - 1")
        end

        commandline -f end-selection
        commandline -C $new_min
        commandline -f begin-selection
        commandline -C $new_last
        set fish_bind_mode default
    else
        set -l new_cur (math "max($line_starts[$start_line], $orig_cursor - $start_line_removed)")
        if test "$fish_cursor_selection_mode" != exclusive -a $new_cur -ge $new_len
            set new_cur (math "$new_len - 1")
        end
        commandline -C $new_cur
        set fish_bind_mode default
    end

    commandline -f repaint-mode
end
