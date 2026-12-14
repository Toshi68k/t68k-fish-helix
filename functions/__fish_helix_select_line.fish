function __fish_helix_select_line --description 'Helix: select line or extend line below (x)'
    set -l count (__fish_helix_consume_count)

    if commandline --selection-start >/dev/null 2>&1
        set -l buf "$(commandline -b)"
        set -l lines (string split \n -- "$buf")
        set -l num_lines (count $lines)

        set -l sel_start (commandline --selection-start)
        set -l sel_end (commandline --selection-end)
        set -l min_pos (math "min($sel_start, $sel_end)")
        set -l max_pos (math "max($sel_start, $sel_end)")
        set -l last_pos $max_pos
        if test "$fish_cursor_selection_mode" != exclusive
            set last_pos (math "max($min_pos, $max_pos - 1)")
        end

        set -l is_full_lines 0
        if test $num_lines -gt 0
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
            for i in (seq $num_lines)
                if test $min_pos -ge $line_starts[$i]
                    set start_line $i
                end
                if test $last_pos -ge $line_starts[$i]
                    set end_line $i
                end
            end

            if test $min_pos -eq $line_starts[$start_line]
                set -l line_end $line_ends[$end_line]
                if test "$fish_cursor_selection_mode" = exclusive
                    if test $max_pos -eq $line_end
                        set is_full_lines 1
                    else if test $end_line -lt $num_lines -a $max_pos -eq (math "$line_end + 1")
                        set is_full_lines 1
                    end
                else
                    if test $max_pos -eq $line_end
                        set is_full_lines 1
                    else if test $end_line -lt $num_lines -a $max_pos -eq (math "$line_end + 1")
                        set is_full_lines 1
                    end
                end
            end
        end

        if test $is_full_lines -eq 1
            set -l cursor (commandline -C)
            if test "$cursor" = "$min_pos" -a "$max_pos" -gt "$min_pos"
                commandline -f swap-selection-start-stop
            end
            for i in (seq $count)
                commandline -f end-of-line forward-char end-of-line
            end
        else
            __fish_helix_extend_to_line_bounds
            if test $count -gt 1
                for i in (seq (math $count - 1))
                    commandline -f end-of-line forward-char end-of-line
                end
            end
        end
    else
        # Select current line and extend if count > 1
        commandline -f beginning-of-line begin-selection end-of-line
        if test $count -gt 1
            for i in (seq (math $count - 1))
                commandline -f end-of-line forward-char end-of-line
            end
        end
    end

    commandline -f repaint-mode
end
