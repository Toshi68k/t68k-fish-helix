function __fish_helix_format --description 'Helix: format selection or buffer via fish_indent (=)'
    set -g __fish_helix_count

    if not command -q fish_indent
        set fish_bind_mode default
        commandline -f repaint-mode
        return
    end

    set -l full_buf (commandline -b | string collect)
    set -l full_len (string length -- "$full_buf")
    if test $full_len -eq 0
        set fish_bind_mode default
        commandline -f repaint-mode
        return
    end

    if commandline --selection-start >/dev/null 2>&1
        set -l sel_start (commandline --selection-start)
        set -l sel_end (commandline --selection-end)
        set -l min_pos (math "min($sel_start, $sel_end)")
        set -l max_pos (math "max($sel_start, $sel_end)")
        set -l last_pos $max_pos
        if test "$fish_cursor_selection_mode" != exclusive -a $max_pos -gt $min_pos
            set last_pos (math "$max_pos - 1")
        end

        set -l sel_len (math "$last_pos - $min_pos + 1")
        if test $max_pos -eq $min_pos -a "$fish_cursor_selection_mode" != exclusive
            set sel_len 0
        end

        if test $sel_len -gt 0
            set -l had_trailing_nl 0
            set -l last_char_idx (math "$last_pos + 1")
            if test $last_char_idx -le $full_len
                if test (count (string sub -s $last_char_idx -l 1 -- "$full_buf")) -eq 2
                    set had_trailing_nl 1
                end
            end

            set -l sel_text (__fish_helix_substr "$full_buf" (math "$min_pos + 1") $sel_len | string collect)
            set -l formatted (printf '%s' "$sel_text" | fish_indent | string collect)
            if test $pipestatus[2] -ne 0
                set fish_bind_mode default
                commandline -f repaint-mode
                return
            end

            if test $had_trailing_nl -eq 1
                set formatted "$formatted"\n
                set sel_text "$sel_text"\n
            end

            if test "$formatted" != "$sel_text"
                set -l prefix ""
                if test $min_pos -gt 0
                    set prefix (__fish_helix_substr "$full_buf" 1 $min_pos | string collect -N)
                end
                set -l suffix ""
                if test (math "$last_pos + 1") -lt $full_len
                    set suffix (__fish_helix_substr "$full_buf" (math "$last_pos + 2") | string collect -N)
                end

                set -l new_buf "$prefix$formatted$suffix"
                commandline -r -- "$new_buf"

                set -l new_sel_len (string length -- "$formatted")
                commandline -f end-selection
                if test $new_sel_len -gt 0
                    set -l new_last (math "$min_pos + $new_sel_len - 1")
                    commandline -C $min_pos
                    commandline -f begin-selection
                    commandline -C $new_last
                else
                    set -l new_len (string length -- "$new_buf")
                    set -l target_pos $min_pos
                    if test $new_len -eq 0
                        set target_pos 0
                    else if test $target_pos -ge $new_len
                        set target_pos (math "$new_len - 1")
                    end
                    commandline -C $target_pos
                end
            end
        end

        set fish_bind_mode default
        commandline -f repaint-mode
        return
    end

    # No active selection: format the entire command buffer
    set -l orig_cursor (commandline -C)
    set -l formatted (printf '%s' "$full_buf" | fish_indent | string collect)
    if test $pipestatus[2] -ne 0
        set fish_bind_mode default
        commandline -f repaint-mode
        return
    end

    if test "$formatted" != "$full_buf"
        commandline -r -- "$formatted"
        set -l new_len (string length -- "$formatted")
        set -l target_pos $orig_cursor
        if test $new_len -eq 0
            set target_pos 0
        else if test $target_pos -ge $new_len
            set target_pos (math "$new_len - 1")
        end
        commandline -C $target_pos
    end

    set fish_bind_mode default
    commandline -f repaint-mode
end
