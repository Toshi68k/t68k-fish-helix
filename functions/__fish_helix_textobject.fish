function __fish_helix_find_word_bounds --argument-names type mode buf cursor_pos
    set -l len (string length -- "$buf")
    if test $len -eq 0
        return 1
    end
    if test $cursor_pos -ge $len
        set cursor_pos (math $len - 1)
    end

    set -l cur_char (string sub -s (math $cursor_pos + 1) -l 1 -- "$buf")

    set -l class 2
    if string match -qr "^\s" -- "$cur_char"
        set class 0
    else if test "$type" = "W"
        set class 1
    else if string match -qr "^[a-zA-Z0-9_]" -- "$cur_char"
        set class 1
    end

    set -l start $cursor_pos
    while test $start -gt 0
        set -l prev_char (string sub -s $start -l 1 -- "$buf")
        set -l prev_class 2
        if string match -qr "^\s" -- "$prev_char"
            set prev_class 0
        else if test "$type" = "W"
            set prev_class 1
        else if string match -qr "^[a-zA-Z0-9_]" -- "$prev_char"
            set prev_class 1
        end
        if test $prev_class -ne $class
            break
        end
        set start (math $start - 1)
    end

    set -l end (math $cursor_pos + 1)
    while test $end -lt $len
        set -l next_char (string sub -s (math $end + 1) -l 1 -- "$buf")
        set -l next_class 2
        if string match -qr "^\s" -- "$next_char"
            set next_class 0
        else if test "$type" = "W"
            set next_class 1
        else if string match -qr "^[a-zA-Z0-9_]" -- "$next_char"
            set next_class 1
        end
        if test $next_class -ne $class
            break
        end
        set end (math $end + 1)
    end

    if test "$mode" = "a" -a $class -ne 0
        while test $end -lt $len
            set -l next_char (string sub -s (math $end + 1) -l 1 -- "$buf")
            if not string match -qr "^\s" -- "$next_char"
                break
            end
            set end (math $end + 1)
        end
    end

    echo $start
    echo $end
end

function __fish_helix_find_arg_bounds --argument-names mode buf cursor_pos
    set -l len (string length -- "$buf")
    if test $len -eq 0
        return 1
    end
    if test $cursor_pos -ge $len
        set cursor_pos (math "$len - 1")
    end

    set -l tok_starts
    set -l tok_ends
    set -l in_tok 0
    set -l tok_start 0
    set -l quote none
    set -l escaped 0
    set -l paren_depth 0
    set -l i 0

    while test $i -lt $len
        set -l c (string sub -s (math "$i + 1") -l 1 -- "$buf")

        if test $escaped -eq 1
            if test $in_tok -eq 0
                set in_tok 1
                set tok_start $i
            end
            set escaped 0
            set i (math "$i + 1")
            continue
        end

        if test "$quote" = single
            if test "$c" = '\\'
                set escaped 1
            else if test "$c" = "'"
                set quote none
            end
            set i (math "$i + 1")
            continue
        end

        if test "$quote" = double
            if test "$c" = '\\'
                set escaped 1
            else if test "$c" = '"'
                set quote none
            end
            set i (math "$i + 1")
            continue
        end

        if test $paren_depth -gt 0
            if test "$c" = '\\'
                set escaped 1
            else if test "$c" = "'"
                set quote single
            else if test "$c" = '"'
                set quote double
            else if test "$c" = '('
                set paren_depth (math "$paren_depth + 1")
            else if test "$c" = ')'
                set paren_depth (math "$paren_depth - 1")
            end
            set i (math "$i + 1")
            continue
        end

        if string match -qr '^\s' -- "$c"
            if test $in_tok -eq 1
                set -a tok_starts $tok_start
                set -a tok_ends (math "$i - 1")
                set in_tok 0
            end
        else if contains -- "$c" ';' '|' '&' '<' '>'
            if test $in_tok -eq 1
                set -a tok_starts $tok_start
                set -a tok_ends (math "$i - 1")
                set in_tok 0
            end
            set -l op_start $i
            if test "$c" != ';'
                while test (math "$i + 1") -lt $len
                    set -l next_c (string sub -s (math "$i + 2") -l 1 -- "$buf")
                    if contains -- "$next_c" '|' '&' '<' '>'
                        set i (math "$i + 1")
                    else
                        break
                    end
                end
            end
            set -a tok_starts $op_start
            set -a tok_ends $i
        else
            if test $in_tok -eq 0
                set in_tok 1
                set tok_start $i
            end
            if test "$c" = '\\'
                set escaped 1
            else if test "$c" = "'"
                set quote single
            else if test "$c" = '"'
                set quote double
            else if test "$c" = '('
                set paren_depth 1
            end
        end

        set i (math "$i + 1")
    end

    if test $in_tok -eq 1
        set -a tok_starts $tok_start
        set -a tok_ends (math "$len - 1")
    end

    set -l num_toks (count $tok_starts)
    if test $num_toks -eq 0
        return 1
    end

    set -l target_idx 0
    for idx in (seq $num_toks)
        if test $cursor_pos -ge $tok_starts[$idx] -a $cursor_pos -le $tok_ends[$idx]
            set target_idx $idx
            break
        end
    end

    if test $target_idx -eq 0
        for idx in (seq $num_toks)
            if test $tok_starts[$idx] -gt $cursor_pos
                set target_idx $idx
                break
            end
        end
    end

    if test $target_idx -eq 0
        return 1
    end

    set -l start $tok_starts[$target_idx]
    set -l end $tok_ends[$target_idx]

    if test "$mode" = a
        set -l had_trailing 0
        while test (math "$end + 1") -lt $len
            set -l next_c (string sub -s (math "$end + 2") -l 1 -- "$buf")
            if test "$next_c" = ' ' -o "$next_c" = \t
                set end (math "$end + 1")
                set had_trailing 1
            else
                break
            end
        end
        if test $had_trailing -eq 0
            while test $start -gt 0
                set -l prev_c (string sub -s $start -l 1 -- "$buf")
                if test "$prev_c" = ' ' -o "$prev_c" = \t
                    set start (math "$start - 1")
                else
                    break
                end
            end
        end
    end

    echo $start
    echo (math "$end + 1")
end

function __fish_helix_find_closest_pair --argument-names buf cursor_pos
    set -l len (string length -- "$buf")
    if test $len -eq 0
        return 1
    end

    set -l pairs
    set -l quote ""
    set -l quote_open -1
    set -l escaped 0

    set -l stack_paren
    set -l stack_bracket
    set -l stack_brace
    set -l stack_angle

    set -l i 0
    while test $i -lt $len
        set -l c (string sub -s (math "$i + 1") -l 1 -- "$buf")

        if test $escaped -eq 1
            set escaped 0
            set i (math "$i + 1")
            continue
        end

        if test "$c" = '\\'
            set escaped 1
            set i (math "$i + 1")
            continue
        end

        if test -n "$quote"
            if test "$c" = "$quote"
                set -a pairs "$quote_open $i"
                set quote ""
                set quote_open -1
                set i (math "$i + 1")
                continue
            end
        else
            if test "$c" = '"' -o "$c" = "'" -o "$c" = '`'
                set quote "$c"
                set quote_open $i
                set i (math "$i + 1")
                continue
            end
        end

        switch "$c"
            case '('
                set -a stack_paren "$i:$quote"
            case ')'
                if test (count $stack_paren) -gt 0
                    set -l top (string split ':' -- $stack_paren[-1])
                    if test "$top[2]" = "$quote"
                        set -e stack_paren[-1]
                        set -a pairs "$top[1] $i"
                    end
                end
            case '['
                set -a stack_bracket "$i:$quote"
            case ']'
                if test (count $stack_bracket) -gt 0
                    set -l top (string split ':' -- $stack_bracket[-1])
                    if test "$top[2]" = "$quote"
                        set -e stack_bracket[-1]
                        set -a pairs "$top[1] $i"
                    end
                end
            case '{'
                set -a stack_brace "$i:$quote"
            case '}'
                if test (count $stack_brace) -gt 0
                    set -l top (string split ':' -- $stack_brace[-1])
                    if test "$top[2]" = "$quote"
                        set -e stack_brace[-1]
                        set -a pairs "$top[1] $i"
                    end
                end
            case '<'
                set -a stack_angle "$i:$quote"
            case '>'
                if test (count $stack_angle) -gt 0
                    set -l top (string split ':' -- $stack_angle[-1])
                    if test "$top[2]" = "$quote"
                        set -e stack_angle[-1]
                        set -a pairs "$top[1] $i"
                    end
                end
        end

        set i (math "$i + 1")
    end

    if test (count $pairs) -eq 0
        return 1
    end

    set -l best_o -1
    set -l best_c -1
    for p in $pairs
        set -l parts (string split ' ' -- $p)
        set -l o $parts[1]
        set -l c $parts[2]
        if test $cursor_pos -ge $o -a $cursor_pos -le $c
            if test $o -gt $best_o
                set best_o $o
                set best_c $c
            else if test $o -eq $best_o -a (math "$c - $o") -lt (math "$best_c - $best_o")
                set best_o $o
                set best_c $c
            end
        end
    end

    if test $best_o -ge 0
        echo $best_o
        echo $best_c
        return 0
    end

    set -l next_o 999999
    set -l next_c -1
    for p in $pairs
        set -l parts (string split ' ' -- $p)
        set -l o $parts[1]
        set -l c $parts[2]
        if test $o -gt $cursor_pos -a $o -lt $next_o
            set next_o $o
            set next_c $c
        end
    end

    if test $next_c -ge 0
        echo $next_o
        echo $next_c
        return 0
    end

    return 1
end

function __fish_helix_find_buffer_bounds --argument-names mode buf
    set -l len (string length -- "$buf")
    if test $len -eq 0
        return 1
    end

    if test "$mode" = a
        echo 0
        echo (math "$len - 1")
        return 0
    end

    set -l lines (string split \n -- "$buf")
    set -l num_lines (count $lines)
    set -l line_starts
    set -l line_ends
    set -l first_nonblank 0
    set -l last_nonblank 0
    set -l cur_pos 0

    for i in (seq $num_lines)
        set -a line_starts $cur_pos
        set -l line_len (string length -- "$lines[$i]")
        set -l end_pos (math "$cur_pos + $line_len - 1")
        set -a line_ends $end_pos
        if not string match -qr '^\s*$' -- "$lines[$i]"
            if test $first_nonblank -eq 0
                set first_nonblank $i
            end
            set last_nonblank $i
        end
        set cur_pos (math "$cur_pos + $line_len + 1")
    end

    if test $first_nonblank -eq 0
        return 1
    end

    echo $line_starts[$first_nonblank]
    echo $line_ends[$last_nonblank]
end

function __fish_helix_find_paragraph_bounds --argument-names mode buf cursor_pos
    set -l len (string length -- "$buf")
    if test $len -eq 0
        return 1
    end
    if test $cursor_pos -ge $len
        set cursor_pos (math "$len - 1")
    end

    set -l lines (string split \n -- "$buf")
    set -l num_lines (count $lines)
    set -l line_starts
    set -l line_ends
    set -l is_blank
    set -l cur_line 1
    set -l cur_pos 0

    for i in (seq $num_lines)
        set -a line_starts $cur_pos
        set -l line_len (string length -- "$lines[$i]")
        set -l end_pos (math "$cur_pos + $line_len - 1")
        set -a line_ends $end_pos
        if string match -qr '^\s*$' -- "$lines[$i]"
            set -a is_blank 1
        else
            set -a is_blank 0
        end
        if test $cursor_pos -ge $cur_pos
            set cur_line $i
        end
        set cur_pos (math "$cur_pos + $line_len + 1")
    end

    set -l start 0
    set -l end -1

    if test $is_blank[$cur_line] -eq 0
        set -l p_start $cur_line
        set -l p_end $cur_line
        while test $p_start -gt 1
            if test $is_blank[(math "$p_start - 1")] -eq 1
                break
            end
            set p_start (math "$p_start - 1")
        end
        while test $p_end -lt $num_lines
            if test $is_blank[(math "$p_end + 1")] -eq 1
                break
            end
            set p_end (math "$p_end + 1")
        end

        set start $line_starts[$p_start]
        set end $line_ends[$p_end]
        if test $p_end -lt $num_lines
            set end (math "$end + 1")
        end

        if test "$mode" = a
            if test $p_end -lt $num_lines; and test $is_blank[(math "$p_end + 1")] -eq 1
                set -l b_end (math "$p_end + 1")
                while test $b_end -lt $num_lines
                    if test $is_blank[(math "$b_end + 1")] -eq 0
                        break
                    end
                    set b_end (math "$b_end + 1")
                end
                set end $line_ends[$b_end]
                if test $b_end -lt $num_lines
                    set end (math "$end + 1")
                end
            else if test $p_start -gt 1; and test $is_blank[(math "$p_start - 1")] -eq 1
                set -l b_start (math "$p_start - 1")
                while test $b_start -gt 1
                    if test $is_blank[(math "$b_start - 1")] -eq 0
                        break
                    end
                    set b_start (math "$b_start - 1")
                end
                set start $line_starts[$b_start]
            end
        end
    else
        set -l b_start $cur_line
        set -l b_end $cur_line
        while test $b_start -gt 1
            if test $is_blank[(math "$b_start - 1")] -eq 0
                break
            end
            set b_start (math "$b_start - 1")
        end
        while test $b_end -lt $num_lines
            if test $is_blank[(math "$b_end + 1")] -eq 0
                break
            end
            set b_end (math "$b_end + 1")
        end

        set start $line_starts[$b_start]
        set end $line_ends[$b_end]
        if test $b_end -lt $num_lines
            set end (math "$end + 1")
        end

        if test "$mode" = a -a $b_end -lt $num_lines
            set -l p_end (math "$b_end + 1")
            while test $p_end -lt $num_lines
                if test $is_blank[(math "$p_end + 1")] -eq 1
                    break
                end
                set p_end (math "$p_end + 1")
            end
            set end $line_ends[$p_end]
            if test $p_end -lt $num_lines
                set end (math "$end + 1")
            end
        end
    end

    if test $end -ge $len
        set end (math "$len - 1")
    end
    if test $end -lt $start
        return 1
    end

    echo $start
    echo $end
end

function __fish_helix_textobject --argument-names target_mode char
    set -g __fish_helix_count
    set -l prev default
    if set -q __fish_helix_prev_mode; and test "$__fish_helix_prev_mode" = visual
        set prev visual
    end

    set -l buf (commandline -b | string collect)
    set -l cursor (commandline -C)
    set -l len (string length -- "$buf")
    if test $len -eq 0
        set -e __fish_helix_prev_mode
        set fish_bind_mode $prev
        commandline -f repaint-mode
        return
    end

    set -l start -1
    set -l end -1

    switch "$char"
        case w W
            set -l bounds (__fish_helix_find_word_bounds "$char" "$target_mode" "$buf" "$cursor")
            if test (count $bounds) -lt 2
                set -e __fish_helix_prev_mode
                set fish_bind_mode $prev
                commandline -f repaint-mode
                return
            end
            set start $bounds[1]
            set end (math "$bounds[2] - 1")
        case a
            set -l bounds (__fish_helix_find_arg_bounds "$target_mode" "$buf" "$cursor")
            if test (count $bounds) -lt 2
                set -e __fish_helix_prev_mode
                set fish_bind_mode $prev
                commandline -f repaint-mode
                return
            end
            set start $bounds[1]
            set end (math "$bounds[2] - 1")
        case m
            set -l pair (__fish_helix_find_closest_pair "$buf" "$cursor")
            if test (count $pair) -lt 2
                set -e __fish_helix_prev_mode
                set fish_bind_mode $prev
                commandline -f repaint-mode
                return
            end
            if test "$target_mode" = i
                set start (math "$pair[1] + 1")
                set end (math "$pair[2] - 1")
            else
                set start $pair[1]
                set end $pair[2]
            end
        case g
            set -l bounds (__fish_helix_find_buffer_bounds "$target_mode" "$buf")
            if test (count $bounds) -lt 2
                set -e __fish_helix_prev_mode
                set fish_bind_mode $prev
                commandline -f repaint-mode
                return
            end
            set start $bounds[1]
            set end $bounds[2]
        case p
            set -l bounds (__fish_helix_find_paragraph_bounds "$target_mode" "$buf" "$cursor")
            if test (count $bounds) -lt 2
                set -e __fish_helix_prev_mode
                set fish_bind_mode $prev
                commandline -f repaint-mode
                return
            end
            set start $bounds[1]
            set end $bounds[2]
        case '*'
            set -l pair (__fish_helix_find_pair "$char" "$buf" "$cursor")
            if test (count $pair) -lt 2
                set -e __fish_helix_prev_mode
                set fish_bind_mode $prev
                commandline -f repaint-mode
                return
            end
            if test "$target_mode" = i
                set start (math "$pair[1] + 1")
                set end (math "$pair[2] - 1")
            else
                set start $pair[1]
                set end $pair[2]
            end
    end

    set -e __fish_helix_prev_mode
    if test $end -lt $start
        commandline -f end-selection
        commandline -C $start
        set fish_bind_mode $prev
        commandline -f repaint-mode
        return
    end

    commandline -f end-selection
    commandline -C $start
    commandline -f begin-selection
    commandline -C $end
    set fish_bind_mode $prev
    commandline -f repaint-mode
end
