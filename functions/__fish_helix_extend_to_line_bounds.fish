function __fish_helix_extend_to_line_bounds --description 'Helix: extend to line bounds (X)'
    set -g __fish_helix_count
    set -l buf "$(commandline -b)"
    set -l lines (string split \n -- "$buf")
    set -l num_lines (count $lines)
    if test $num_lines -eq 0
        return
    end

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

    set -l start_line 1
    set -l end_line 1

    if commandline --selection-start >/dev/null 2>&1
        set -l sel_start (commandline --selection-start)
        set -l sel_end (commandline --selection-end)
        set -l min_pos (math "min($sel_start, $sel_end)")
        set -l max_pos (math "max($sel_start, $sel_end)")
        set -l last_pos $max_pos
        if test "$fish_cursor_selection_mode" != exclusive
            set last_pos (math "max($min_pos, $max_pos - 1)")
        end

        for i in (seq $num_lines)
            if test $min_pos -ge $line_starts[$i]
                set start_line $i
            end
            if test $last_pos -ge $line_starts[$i]
                set end_line $i
            end
        end
    else
        set -l pos (commandline -C)
        for i in (seq $num_lines)
            if test $pos -ge $line_starts[$i]
                set start_line $i
                set end_line $i
            end
        end
    end

    set -l new_start $line_starts[$start_line]
    set -l new_end $line_ends[$end_line]
    if test "$fish_cursor_selection_mode" = exclusive
        if test $end_line -lt $num_lines
            set new_end (math "$new_end + 1")
        end
    else
        if test $end_line -eq $num_lines -a $new_end -gt $new_start
            set new_end (math "$new_end - 1")
        end
    end

    commandline -f end-selection
    commandline -C $new_start
    commandline -f begin-selection
    commandline -C $new_end
    commandline -f repaint-mode
end
