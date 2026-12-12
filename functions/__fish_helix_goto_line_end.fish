function __fish_helix_goto_line_end --description 'Helix: move to end of current line without accepting autosuggestions'
    set -l buf "$(commandline -b)"
    set -l len (string length -- "$buf")
    if test $len -eq 0
        return
    end

    set -l pos (commandline -C)
    if test $pos -gt $len
        set pos $len
    end

    set -l lines (string split \n -- "$buf")
    set -l num_lines (count $lines)
    set -l cur_pos 0
    for i in (seq $num_lines)
        set -l line_len (string length -- "$lines[$i]")
        set -l line_start $cur_pos
        set -l line_end (math "$cur_pos + $line_len")
        if test $pos -le $line_end
            set -l target $line_end
            if test "$fish_cursor_end_mode" != exclusive -a $line_end -gt $line_start
                set target (math "$line_end - 1")
            end
            commandline -C $target
            return
        end
        set cur_pos (math "$line_end + 1")
    end
end
