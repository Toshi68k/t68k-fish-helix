function __fish_helix_match_bracket --description 'Helix: jump to matching bracket or quote (mm / gm)'
    set -g __fish_helix_count
    set -l buf "$(commandline -b)"
    set -l len (string length -- "$buf")
    if test $len -eq 0
        return
    end

    if test "$fish_bind_mode" = default
        commandline -f end-selection
    end

    set -l pos (commandline -C)
    if test $pos -lt $len
        set -l ch (string sub -s (math $pos + 1) -l 1 -- "$buf")
        if contains -- "$ch" '<' '>' '"' "'" '`'
            set -l pair (__fish_helix_find_pair "$ch" "$buf" "$pos")
            if test (count $pair) -eq 2
                set -l target $pos
                if test $pos -eq $pair[1]
                    set target $pair[2]
                else if test $pos -eq $pair[2]
                    set target $pair[1]
                end
                if test $target -ne $pos
                    commandline -C $target
                    commandline -f repaint-mode
                    return
                end
            end
        end
    end

    commandline -f jump-to-matching-bracket repaint-mode
end
