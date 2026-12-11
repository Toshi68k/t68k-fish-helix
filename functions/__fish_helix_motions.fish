# Word and character motion helpers for Helix keybindings

# Helper: categorize character into word class
# class 0: whitespace (\s)
# class 1: word character ([a-zA-Z0-9_] for w/b/e; all non-whitespace for W/B/E)
# class 2: punctuation / symbol character (everything else, e.g. ", =, -, (, etc.)
function __fish_helix_char_class --argument-names type ch
    if string match -qr '^\s' -- "$ch"
        echo 0
        return
    end
    if test "$type" = "w" -o "$type" = "b" -o "$type" = "e"
        if string match -qr '^[a-zA-Z0-9_]' -- "$ch"
            echo 1
        else
            echo 2
        end
    else
        echo 1
    end
end

# Helper: find end index of next word/BIGWORD (inclusive index)
function __fish_helix_find_next_word_end --argument-names type buf cursor_pos
    set -l len (string length -- "$buf")
    if test $len -eq 0
        echo $cursor_pos
        return
    end
    if test $cursor_pos -ge $len
        echo (math $len - 1)
        return
    end

    set -l pos $cursor_pos

    # If on whitespace, advance past whitespace first
    while test $pos -lt $len
        set -l ch (string sub -s (math $pos + 1) -l 1 -- "$buf")
        if not string match -qr '^\s' -- "$ch"
            break
        end
        set pos (math $pos + 1)
    end
    if test $pos -ge $len
        echo (math $len - 1)
        return
    end

    set -l word_start $pos
    set -l cur_char (string sub -s (math $pos + 1) -l 1 -- "$buf")
    set -l class (__fish_helix_char_class "$type" "$cur_char")

    # Advance past characters of the same word class
    while test $pos -lt $len
        set -l ch (string sub -s (math $pos + 1) -l 1 -- "$buf")
        set -l ch_class (__fish_helix_char_class "$type" "$ch")
        if test $ch_class -ne $class
            break
        end
        set pos (math $pos + 1)
    end

    # Advance past trailing whitespace
    while test $pos -lt $len
        set -l ch (string sub -s (math $pos + 1) -l 1 -- "$buf")
        if not string match -qr '^\s' -- "$ch"
            break
        end
        set pos (math $pos + 1)
    end

    if test $pos -gt $word_start
        echo (math $pos - 1)
    else
        echo $word_start
    end
end

# Helper: find start index of previous word/BIGWORD
function __fish_helix_find_prev_word_start --argument-names type buf pos
    set -l len (string length -- "$buf")
    if test $len -eq 0 -o $pos -le 0
        echo 0
        return
    end

    set -l cur $pos
    if test $cur -ge $len
        set cur (math $len - 1)
    end

    # Step 1: If on whitespace, skip all whitespace backwards
    while test $cur -gt 0
        set -l ch (string sub -s (math $cur + 1) -l 1 -- "$buf")
        if not string match -qr '^\s' -- "$ch"
            break
        end
        set cur (math $cur - 1)
    end

    set -l ch (string sub -s (math $cur + 1) -l 1 -- "$buf")
    set -l class (__fish_helix_char_class "$type" "$ch")

    # Step 2: Skip characters of the same word class backwards
    while test $cur -gt 0
        set -l prev_ch (string sub -s $cur -l 1 -- "$buf")
        set -l prev_class (__fish_helix_char_class "$type" "$prev_ch")
        if test $prev_class -ne $class
            break
        end
        set cur (math $cur - 1)
    end

    echo $cur
end

# Helper: compute one Helix `e`/`E` word-end step from 0-based `pos`.
# Prints two lines: `start` and `target_end` (both 0-based inclusive).
function __fish_helix_step_word_end --argument-names type buf pos
    set -l len (string length -- "$buf")
    if test $len -eq 0
        echo 0
        echo 0
        return
    end
    if test $pos -ge (math $len - 1)
        echo (math $len - 1)
        echo (math $len - 1)
        return
    end

    set -l start $pos
    set -l cur_char (string sub -s (math $pos + 1) -l 1 -- "$buf")
    set -l next_char (string sub -s (math $pos + 2) -l 1 -- "$buf")
    set -l cur_class (__fish_helix_char_class "$type" "$cur_char")
    set -l next_class (__fish_helix_char_class "$type" "$next_char")
    if test $cur_class -ne 0 -a $cur_class -ne $next_class
        set start (math $pos + 1)
    end

    set -l end_pos $start
    while test $end_pos -lt $len
        set -l ch (string sub -s (math $end_pos + 1) -l 1 -- "$buf")
        if not string match -qr '^\s' -- "$ch"
            break
        end
        set end_pos (math $end_pos + 1)
    end

    if test $end_pos -ge $len
        echo $start
        echo (math $len - 1)
        return
    end

    set -l word_ch (string sub -s (math $end_pos + 1) -l 1 -- "$buf")
    set -l word_class (__fish_helix_char_class "$type" "$word_ch")
    while test $end_pos -lt $len
        set -l ch (string sub -s (math $end_pos + 1) -l 1 -- "$buf")
        set -l ch_class (__fish_helix_char_class "$type" "$ch")
        if test $ch_class -ne $word_class
            break
        end
        set end_pos (math $end_pos + 1)
    end

    echo $start
    echo (math $end_pos - 1)
end

# Helix Normal mode movements (Selection-First):
function __fish_helix_normal_w --description 'Helix normal mode: select next word start (w)'
    set -l count (__fish_helix_consume_count)
    set -l buf "$(commandline -b)"
    set -l cursor (commandline -C)
    set -l len (string length -- "$buf")
    if test $len -eq 0 -o $cursor -ge $len
        return
    end

    set -l start $cursor
    if test (math $cursor + 1) -lt $len
        set -l cur_char (string sub -s (math $cursor + 1) -l 1 -- "$buf")
        set -l next_char (string sub -s (math $cursor + 2) -l 1 -- "$buf")
        set -l cur_class (__fish_helix_char_class "w" "$cur_char")
        set -l next_class (__fish_helix_char_class "w" "$next_char")
        if test $cur_class -ne $next_class -a $next_class -ne 0
            set start (math $cursor + 1)
        end
    end

    while test $start -lt $len
        set -l ch (string sub -s (math $start + 1) -l 1 -- "$buf")
        if not string match -qr '^\s' -- "$ch"
            break
        end
        set start (math $start + 1)
    end
    if test $start -ge $len
        return
    end

    set -l target_end $start
    for i in (seq $count)
        if test $i -gt 1
            if test (math $target_end + 1) -ge $len
                set start (math $len - 1)
                set target_end (math $len - 1)
                break
            end
            set target_end (math $target_end + 1)
            while test $target_end -lt $len
                set -l ch (string sub -s (math $target_end + 1) -l 1 -- "$buf")
                if not string match -qr '^\s' -- "$ch"
                    break
                end
                set target_end (math $target_end + 1)
            end
            if test $target_end -ge $len
                break
            end
            set start $target_end
        end
        set target_end (__fish_helix_find_next_word_end "w" "$buf" $target_end)
    end

    set -l diff (math "$target_end - $start")

    commandline -f end-selection
    commandline -C $start
    commandline -f begin-selection
    set -l idx 0
    while test $idx -lt $diff
        commandline -f forward-char
        set idx (math $idx + 1)
    end
    commandline -f repaint-mode
end

function __fish_helix_normal_b --description 'Helix normal mode: select prev word start (b)'
    set -l count (__fish_helix_consume_count)
    set -l buf "$(commandline -b)"
    set -l cursor (commandline -C)
    set -l len (string length -- "$buf")
    if test $len -eq 0 -o $cursor -le 0
        return
    end
    if test $cursor -ge $len
        set cursor (math $len - 1)
    end

    set -l anchor $cursor
    set -l cur_char (string sub -s (math $cursor + 1) -l 1 -- "$buf")
    set -l prev_char (string sub -s $cursor -l 1 -- "$buf")
    set -l cur_class (__fish_helix_char_class "w" "$cur_char")
    set -l prev_class (__fish_helix_char_class "w" "$prev_char")
    if test $cur_class -ne 0 -a $cur_class -ne $prev_class
        set anchor (math $cursor - 1)
    end

    set -l target_pos $anchor
    for i in (seq $count)
        if test $i -gt 1
            if test $target_pos -le 0
                break
            end
            set anchor (math $target_pos - 1)
            set target_pos $anchor
        end
        set target_pos (__fish_helix_find_prev_word_start "w" "$buf" $target_pos)
    end

    set -l diff (math "$anchor - $target_pos")
    commandline -f end-selection
    commandline -C $anchor
    commandline -f begin-selection
    set -l idx 0
    while test $idx -lt $diff
        commandline -f backward-char
        set idx (math $idx + 1)
    end
    commandline -f repaint-mode
end

function __fish_helix_normal_e --description 'Helix normal mode: select next word end (e)'
    set -l count (__fish_helix_consume_count)
    set -l buf "$(commandline -b)"
    set -l cursor (commandline -C)
    set -l len (string length -- "$buf")
    if test $len -eq 0 -o $cursor -ge $len
        return
    end

    set -l pos $cursor
    set -l start $cursor
    set -l target_end $cursor
    for i in (seq $count)
        set -l step (__fish_helix_step_word_end "e" "$buf" $pos)
        set start $step[1]
        set target_end $step[2]
        set pos $target_end
    end

    set -l diff (math "$target_end - $start")
    commandline -f end-selection
    commandline -C $start
    commandline -f begin-selection
    set -l idx 0
    while test $idx -lt $diff
        commandline -f forward-char
        set idx (math $idx + 1)
    end
    commandline -f repaint-mode
end

function __fish_helix_normal_W --description 'Helix normal mode: select next WORD start (W)'
    set -l count (__fish_helix_consume_count)
    set -l buf "$(commandline -b)"
    set -l cursor (commandline -C)
    set -l len (string length -- "$buf")
    if test $len -eq 0 -o $cursor -ge $len
        return
    end

    set -l start $cursor
    if test (math $cursor + 1) -lt $len
        set -l cur_char (string sub -s (math $cursor + 1) -l 1 -- "$buf")
        set -l next_char (string sub -s (math $cursor + 2) -l 1 -- "$buf")
        set -l cur_class (__fish_helix_char_class "W" "$cur_char")
        set -l next_class (__fish_helix_char_class "W" "$next_char")
        if test $cur_class -ne $next_class -a $next_class -ne 0
            set start (math $cursor + 1)
        end
    end

    while test $start -lt $len
        set -l ch (string sub -s (math $start + 1) -l 1 -- "$buf")
        if not string match -qr '^\s' -- "$ch"
            break
        end
        set start (math $start + 1)
    end
    if test $start -ge $len
        return
    end

    set -l target_end $start
    for i in (seq $count)
        if test $i -gt 1
            if test (math $target_end + 1) -ge $len
                set start (math $len - 1)
                set target_end (math $len - 1)
                break
            end
            set target_end (math $target_end + 1)
            while test $target_end -lt $len
                set -l ch (string sub -s (math $target_end + 1) -l 1 -- "$buf")
                if not string match -qr '^\s' -- "$ch"
                    break
                end
                set target_end (math $target_end + 1)
            end
            if test $target_end -ge $len
                break
            end
            set start $target_end
        end
        set target_end (__fish_helix_find_next_word_end "W" "$buf" $target_end)
    end

    set -l diff (math "$target_end - $start")

    commandline -f end-selection
    commandline -C $start
    commandline -f begin-selection
    set -l idx 0
    while test $idx -lt $diff
        commandline -f forward-char
        set idx (math $idx + 1)
    end
    commandline -f repaint-mode
end

function __fish_helix_normal_B --description 'Helix normal mode: select prev WORD start (B)'
    set -l count (__fish_helix_consume_count)
    set -l buf "$(commandline -b)"
    set -l cursor (commandline -C)
    set -l len (string length -- "$buf")
    if test $len -eq 0 -o $cursor -le 0
        return
    end
    if test $cursor -ge $len
        set cursor (math $len - 1)
    end

    set -l anchor $cursor
    set -l cur_char (string sub -s (math $cursor + 1) -l 1 -- "$buf")
    set -l prev_char (string sub -s $cursor -l 1 -- "$buf")
    set -l cur_class (__fish_helix_char_class "B" "$cur_char")
    set -l prev_class (__fish_helix_char_class "B" "$prev_char")
    if test $cur_class -ne 0 -a $cur_class -ne $prev_class
        set anchor (math $cursor - 1)
    end

    set -l target_pos $anchor
    for i in (seq $count)
        if test $i -gt 1
            if test $target_pos -le 0
                break
            end
            set anchor (math $target_pos - 1)
            set target_pos $anchor
        end
        set target_pos (__fish_helix_find_prev_word_start "B" "$buf" $target_pos)
    end

    set -l diff (math "$anchor - $target_pos")
    commandline -f end-selection
    commandline -C $anchor
    commandline -f begin-selection
    set -l idx 0
    while test $idx -lt $diff
        commandline -f backward-char
        set idx (math $idx + 1)
    end
    commandline -f repaint-mode
end

function __fish_helix_normal_E --description 'Helix normal mode: select next WORD end (E)'
    set -l count (__fish_helix_consume_count)
    set -l buf "$(commandline -b)"
    set -l cursor (commandline -C)
    set -l len (string length -- "$buf")
    if test $len -eq 0 -o $cursor -ge $len
        return
    end

    set -l pos $cursor
    set -l start $cursor
    set -l target_end $cursor
    for i in (seq $count)
        set -l step (__fish_helix_step_word_end "E" "$buf" $pos)
        set start $step[1]
        set target_end $step[2]
        set pos $target_end
    end

    set -l diff (math "$target_end - $start")
    commandline -f end-selection
    commandline -C $start
    commandline -f begin-selection
    set -l idx 0
    while test $idx -lt $diff
        commandline -f forward-char
        set idx (math $idx + 1)
    end
    commandline -f repaint-mode
end

function __fish_helix_visual_w --description 'Helix visual mode: extend selection to next word start'
    set -l count (__fish_helix_consume_count)
    set -l buf "$(commandline -b)"
    set -l len (string length -- "$buf")
    set -l cursor (commandline -C)
    set -l target_end $cursor
    for i in (seq $count)
        if test (math $target_end + 1) -ge $len
            if test $len -gt 0
                set target_end (math $len - 1)
            end
            break
        end
        set -l cur_char (string sub -s (math $target_end + 1) -l 1 -- "$buf")
        set -l next_char (string sub -s (math $target_end + 2) -l 1 -- "$buf")
        set -l search_start (math $target_end + 1)
        if not string match -qr '^\s' -- "$cur_char"; and string match -qr '^\s' -- "$next_char"
            set search_start $target_end
        end
        set target_end (__fish_helix_find_next_word_end "w" "$buf" $search_start)
    end
    set -l diff (math "$target_end - $cursor")
    set -l idx 0
    while test $idx -lt $diff
        commandline -f forward-char
        set idx (math $idx + 1)
    end
    commandline -f repaint-mode
end

function __fish_helix_visual_W --description 'Helix visual mode: extend selection to next WORD start'
    set -l count (__fish_helix_consume_count)
    set -l buf "$(commandline -b)"
    set -l len (string length -- "$buf")
    set -l cursor (commandline -C)
    set -l target_end $cursor
    for i in (seq $count)
        if test (math $target_end + 1) -ge $len
            if test $len -gt 0
                set target_end (math $len - 1)
            end
            break
        end
        set -l cur_char (string sub -s (math $target_end + 1) -l 1 -- "$buf")
        set -l next_char (string sub -s (math $target_end + 2) -l 1 -- "$buf")
        set -l search_start (math $target_end + 1)
        if not string match -qr '^\s' -- "$cur_char"; and string match -qr '^\s' -- "$next_char"
            set search_start $target_end
        end
        set target_end (__fish_helix_find_next_word_end "W" "$buf" $search_start)
    end
    set -l diff (math "$target_end - $cursor")
    set -l idx 0
    while test $idx -lt $diff
        commandline -f forward-char
        set idx (math $idx + 1)
    end
    commandline -f repaint-mode
end

function __fish_helix_visual_b --description 'Helix visual mode: extend selection to prev word start'
    set -l count (__fish_helix_consume_count)
    set -l buf "$(commandline -b)"
    set -l cursor (commandline -C)
    set -l target_start $cursor
    for i in (seq $count)
        if test $target_start -le 0
            break
        end
        set target_start (__fish_helix_find_prev_word_start "w" "$buf" (math $target_start - 1))
    end
    set -l diff (math "$cursor - $target_start")
    set -l idx 0
    while test $idx -lt $diff
        commandline -f backward-char
        set idx (math $idx + 1)
    end
    commandline -f repaint-mode
end

function __fish_helix_visual_B --description 'Helix visual mode: extend selection to prev WORD start'
    set -l count (__fish_helix_consume_count)
    set -l buf "$(commandline -b)"
    set -l cursor (commandline -C)
    set -l target_start $cursor
    for i in (seq $count)
        if test $target_start -le 0
            break
        end
        set target_start (__fish_helix_find_prev_word_start "B" "$buf" (math $target_start - 1))
    end
    set -l diff (math "$cursor - $target_start")
    set -l idx 0
    while test $idx -lt $diff
        commandline -f backward-char
        set idx (math $idx + 1)
    end
    commandline -f repaint-mode
end

function __fish_helix_visual_h --description 'Helix visual mode: extend selection left (h)'
    __fish_helix_run_count backward-char
    commandline -f repaint-mode
end

function __fish_helix_visual_l --description 'Helix visual mode: extend selection right (l)'
    __fish_helix_run_count forward-char
    commandline -f repaint-mode
end

function __fish_helix_visual_k --description 'Helix visual mode: extend selection up (k)'
    __fish_helix_run_count up-line
    commandline -f repaint-mode
end

function __fish_helix_visual_j --description 'Helix visual mode: extend selection down (j)'
    __fish_helix_run_count down-line
    commandline -f repaint-mode
end

function __fish_helix_visual_e --description 'Helix visual mode: extend selection to word end (e)'
    set -l count (__fish_helix_consume_count)
    set -l buf "$(commandline -b)"
    set -l cursor (commandline -C)
    set -l len (string length -- "$buf")
    if test $len -eq 0 -o $cursor -ge (math $len - 1)
        commandline -f repaint-mode
        return
    end

    set -l target_end $cursor
    for i in (seq $count)
        set -l step (__fish_helix_step_word_end "e" "$buf" $target_end)
        set target_end $step[2]
    end

    set -l diff (math "$target_end - $cursor")
    set -l idx 0
    while test $idx -lt $diff
        commandline -f forward-char
        set idx (math $idx + 1)
    end
    commandline -f repaint-mode
end

function __fish_helix_visual_E --description 'Helix visual mode: extend selection to WORD end (E)'
    set -l count (__fish_helix_consume_count)
    set -l buf "$(commandline -b)"
    set -l cursor (commandline -C)
    set -l len (string length -- "$buf")
    if test $len -eq 0 -o $cursor -ge (math $len - 1)
        commandline -f repaint-mode
        return
    end

    set -l target_end $cursor
    for i in (seq $count)
        set -l step (__fish_helix_step_word_end "E" "$buf" $target_end)
        set target_end $step[2]
    end

    set -l diff (math "$target_end - $cursor")
    set -l idx 0
    while test $idx -lt $diff
        commandline -f forward-char
        set idx (math $idx + 1)
    end
    commandline -f repaint-mode
end

function __fish_helix_normal_h --description 'Helix normal mode: collapse selection and move left (h)'
    set -l count (__fish_helix_consume_count)
    commandline -f end-selection
    for i in (seq $count)
        commandline -f backward-char
    end
    commandline -f repaint-mode
end

function __fish_helix_normal_l --description 'Helix normal mode: collapse selection and move right (l)'
    set -l count (__fish_helix_consume_count)
    commandline -f end-selection
    for i in (seq $count)
        commandline -f forward-char
    end
    commandline -f repaint-mode
end

function __fish_helix_normal_k --description 'Helix normal mode: collapse selection and move up (k)'
    set -l count (__fish_helix_consume_count)
    commandline -f end-selection
    for i in (seq $count)
        if test "$fish_helix_atuin_up" = true -a $count -eq 1; and __fish_helix_is_atuin_enabled
            if not functions -q _atuin_bind_up; and type -q atuin
                atuin init fish | source
            end
            if functions -q _atuin_bind_up
                _atuin_bind_up
                continue
            end
        end

        if functions -q up-or-search
            up-or-search
        else
            commandline -f up-line
        end
    end
    commandline -f repaint-mode
end

function __fish_helix_normal_j --description 'Helix normal mode: collapse selection and move down (j)'
    set -l count (__fish_helix_consume_count)
    commandline -f end-selection
    for i in (seq $count)
        if functions -q down-or-search
            down-or-search
        else
            commandline -f down-line
        end
    end
    commandline -f repaint-mode
end
