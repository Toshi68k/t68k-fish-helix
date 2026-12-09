function __fish_helix_substr --argument-names text start len --description 'Helix: extract substring preserving internal and trailing newlines'
    set -l parts
    if test -n "$len"
        if test $len -le 0
            return
        end
        set parts (string sub -s $start -l $len -- "$text")
    else
        set parts (string sub -s $start -- "$text")
    end

    if test (count $parts) -eq 0
        return
    end

    printf '%s' "$parts[1]"
    for p in $parts[2..-1]
        printf '\n%s' "$p"
    end
end
