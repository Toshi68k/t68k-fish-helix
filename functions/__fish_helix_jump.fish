function __fish_helix_prepare_jump --argument-names kind --description 'Helix: prepare character jump motion (f/F/t/T)'
    if test "$fish_bind_mode" = visual
        set -g __fish_helix_jump_prev_mode visual
    else
        set -g __fish_helix_jump_prev_mode default
    end
    set -g __fish_helix_jump_kind $kind
    set fish_bind_mode helix_jump
    commandline -f repaint-mode
end

function __fish_helix_cancel_jump --description 'Helix: cancel pending character jump motion'
    set -g __fish_helix_count
    set -l prev default
    if set -q __fish_helix_jump_prev_mode; and test "$__fish_helix_jump_prev_mode" = visual
        set prev visual
    end
    set -e __fish_helix_jump_kind
    set -e __fish_helix_jump_prev_mode
    set fish_bind_mode $prev
    commandline -f repaint-mode
end

function __fish_helix_do_jump --argument-names kind target_char count mode --description 'Helix: jump to or till target character with count'
    set -l buf "$(commandline -b)"
    set -l len (string length -- "$buf")
    if test $len -eq 0
        commandline -f repaint-mode
        return
    end

    set -l cursor (commandline -C)
    if test $cursor -ge $len
        set cursor (math "$len - 1")
    end

    set -l pat (string escape --style=regex -- "$target_char")
    set -l target_pos -1

    if test "$kind" = f -o "$kind" = t
        set -l start_idx (math "$cursor + 1")
        if test "$kind" = t
            set start_idx (math "$cursor + 2")
        end
        if test $start_idx -lt $len
            set -l tail (__fish_helix_substr "$buf" (math "$start_idx + 1") | string collect -N)
            set -l matches (string match -r -a -n -- "$pat" "$tail")
            if test (count $matches) -ge $count
                set -l m_parts (string split ' ' -- $matches[$count])
                set -l match_pos (math "$start_idx + $m_parts[1] - 1")
                set target_pos $match_pos
                if test "$kind" = t
                    set target_pos (math "$match_pos - 1")
                end
            end
        end
    else
        set -l end_idx (math "$cursor - 1")
        if test "$kind" = T
            set end_idx (math "$cursor - 2")
        end
        if test $end_idx -ge 0
            set -l prefix (__fish_helix_substr "$buf" 1 (math "$end_idx + 1") | string collect -N)
            set -l matches (string match -r -a -n -- "$pat" "$prefix")
            set -l m_count (count $matches)
            if test $m_count -ge $count
                set -l idx (math "$m_count - $count + 1")
                set -l m_parts (string split ' ' -- $matches[$idx])
                set -l match_pos (math "$m_parts[1] - 1")
                set target_pos $match_pos
                if test "$kind" = T
                    set target_pos (math "$match_pos + 1")
                end
            end
        end
    end

    if test $target_pos -lt 0
        commandline -f repaint-mode
        return
    end

    if test "$mode" != visual
        commandline -f end-selection
        commandline -C $cursor
        commandline -f begin-selection
    end
    commandline -C $target_pos
    commandline -f repaint-mode
end

function __fish_helix_execute_jump --argument-names key --description 'Helix: execute pending character jump motion'
    set -l count (__fish_helix_consume_count)
    set -l kind f
    if set -q __fish_helix_jump_kind
        set kind $__fish_helix_jump_kind
    end
    set -l prev default
    if set -q __fish_helix_jump_prev_mode; and test "$__fish_helix_jump_prev_mode" = visual
        set prev visual
    end
    set -e __fish_helix_jump_kind
    set -e __fish_helix_jump_prev_mode
    set fish_bind_mode $prev

    if test "$key" = enter
        if test "$kind" = f -o "$kind" = t
            if test "$prev" != visual
                commandline -f end-selection begin-selection
            end
            __fish_helix_goto_line_end
        else
            if test "$prev" != visual
                commandline -f end-selection begin-selection
            end
            commandline -f beginning-of-line
        end
        commandline -f repaint-mode
        return
    end

    if test (string length -- "$key") -ne 1
        commandline -f repaint-mode
        return
    end

    set -g __fish_helix_last_jump_kind $kind
    set -g __fish_helix_last_jump_char "$key"
    __fish_helix_do_jump "$kind" "$key" $count "$prev"
end

function __fish_helix_repeat_jump --argument-names direction mode --description 'Helix: repeat last character jump motion (Alt+. / Alt+,)'
    set -l count (__fish_helix_consume_count)
    if not set -q __fish_helix_last_jump_kind; or not set -q __fish_helix_last_jump_char
        commandline -f repaint-mode
        return
    end

    set -l kind $__fish_helix_last_jump_kind
    if test "$direction" = reverse
        switch $kind
            case f
                set kind F
            case F
                set kind f
            case t
                set kind T
            case T
                set kind t
        end
    end

    set -l effective_mode $mode
    if test -z "$effective_mode"
        set effective_mode $fish_bind_mode
    end
    __fish_helix_do_jump "$kind" "$__fish_helix_last_jump_char" $count "$effective_mode"
end
