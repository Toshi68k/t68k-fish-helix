# Register support for Helix keybindings

function __fish_helix_select_register --argument-names mode --description 'Helix: enter register selection mode (")'
    if test "$mode" = visual -o "$fish_bind_mode" = visual -o "$fish_bind_mode" = helix_register_visual
        set -g __fish_helix_prev_mode visual
        set fish_bind_mode helix_register_visual
    else
        set -g __fish_helix_prev_mode default
        set fish_bind_mode helix_register
    end
    commandline -f repaint-mode
end

function __fish_helix_set_active_register --argument-names reg --description 'Helix: activate selected register'
    set -g __fish_helix_register "$reg"
    set -l prev default
    if set -q __fish_helix_prev_mode; and test "$__fish_helix_prev_mode" = visual
        set prev visual
    end
    set -e __fish_helix_prev_mode
    set fish_bind_mode $prev
    commandline -f repaint-mode
end

function __fish_helix_handle_register_key --argument-names key --description 'Helix: handle register selection key via get-key'
    if test (string length -- "$key") -eq 1; and string match -qr '^[a-zA-Z0-9+*_"/:%]$' -- "$key"
        set -l lower_r (string lower -- "$key")
        __fish_helix_set_active_register "$lower_r"
    else
        set -l prev default
        if set -q __fish_helix_prev_mode; and test "$__fish_helix_prev_mode" = visual
            set prev visual
        end
        set -e __fish_helix_prev_mode
        set -e __fish_helix_register
        set fish_bind_mode $prev
        commandline -f repaint-mode
    end
end

function __fish_helix_consume_register --description 'Helix: consume and reset active register'
    set -e __fish_helix_prev_mode
    if set -q __fish_helix_register; and test -n "$__fish_helix_register"
        set -l reg $__fish_helix_register
        set -e __fish_helix_register
        echo $reg
    else
        echo '"'
    end
end

function __fish_helix_get_register --argument-names reg --description 'Helix: get register contents'
    if test -z "$reg"
        set reg '"'
    end

    switch $reg
        case '_'
            # Black hole: always empty
            return
        case '+'
            # System clipboard
            fish_clipboard_paste
        case '\*'
            # Primary selection or clipboard fallback
            if type -q wl-paste
                wl-paste --primary 2>/dev/null; or fish_clipboard_paste
            else if type -q xsel
                xsel -p -o 2>/dev/null; or fish_clipboard_paste
            else if type -q pbpaste
                pbpaste
            else
                fish_clipboard_paste
            end
        case '"'
            # Default register: last yanked/deleted text
            if set -q __fish_helix_reg_default
                printf '%s' "$__fish_helix_reg_default"
            end
        case '/'
            # Last search pattern
            if set -q __fish_helix_reg_slash
                printf '%s' "$__fish_helix_reg_slash"
            end
        case ':'
            # Last executed command from history
            if test (count $history) -gt 0
                printf '%s' "$history[1]"
            end
        case '%'
            # Entire command buffer
            printf '%s' "$(commandline -b)"
        case '*'
            # Named register (a-z, 0-9)
            set -l var "__fish_helix_reg_$reg"
            if set -q $var
                printf '%s' "$$var"
            end
    end
end

function __fish_helix_set_register --argument-names reg text --description 'Helix: store text in register'
    if test -z "$reg"
        set reg '"'
    end

    # Always update default register unless black hole register was explicitly selected
    if test "$reg" != '_'
        set -g __fish_helix_reg_default "$text"
    end

    switch $reg
        case '_'
            # Black hole: discard, do not write
            return
        case '+'
            # System clipboard
            printf '%s' "$text" | fish_clipboard_copy
        case '\*'
            # Primary selection
            if type -q wl-copy
                printf '%s' "$text" | wl-copy --primary 2>/dev/null; or printf '%s' "$text" | fish_clipboard_copy
            else if type -q xsel
                printf '%s' "$text" | xsel -p -i 2>/dev/null; or printf '%s' "$text" | fish_clipboard_copy
            else
                printf '%s' "$text" | fish_clipboard_copy
            end
        case '"'
            # Default register already updated above
            return
        case '/'
            set -g __fish_helix_reg_slash "$text"
        case ':' '%'
            # Read-only in Helix, do not overwrite
            return
        case '*'
            # Named register
            set -g "__fish_helix_reg_$reg" "$text"
    end
end

function __fish_helix_show_registers --description 'Helix: display active registers (<space>")'
    set -l pager cat
    if test -t 1; and command -v less >/dev/null 2>&1
        set pager less -FRX
    else if command -v more >/dev/null 2>&1; and test -t 1
        set pager more
    end

    set -l c_title (set_color --bold cyan)
    set -l c_key (set_color --bold green)
    set -l c_label (set_color yellow)
    set -l c_val (set_color normal)
    set -l c_dim (set_color brblack)
    set -l c_reset (set_color normal)

    set -l lines "" \
        "$c_title Helix Registers$c_reset" \
        "$c_dim================================================================================$c_reset"

    function __fish_helix_reg_line --no-scope-shadowing --argument-names key label val
        if test -n "$val"
            set -l preview (string replace -a \n ' ' -- "$val" | string sub -l 60)
            set -a lines "  $c_key$key$c_reset $c_label$label$c_reset: $c_val$preview$c_reset"
        end
    end

    # Special registers
    if set -q __fish_helix_reg_default
        __fish_helix_reg_line '"' "(default)  " "$__fish_helix_reg_default"
    end

    set -l clip (fish_clipboard_paste 2>/dev/null | string collect)
    __fish_helix_reg_line '+' "(clipboard)" "$clip"

    set -l primary (__fish_helix_get_register '*' 2>/dev/null | string collect)
    __fish_helix_reg_line '*' "(primary)  " "$primary"

    if set -q __fish_helix_reg_slash
        __fish_helix_reg_line '/' "(search)   " "$__fish_helix_reg_slash"
    end

    if test (count $history) -gt 0
        __fish_helix_reg_line ':' "(last cmd) " "$history[1]"
    end

    set -l cur_buf "$(commandline -b 2>/dev/null)"
    __fish_helix_reg_line '%' "(buffer)   " "$cur_buf"

    # Named registers
    set -l all_named a b c d e f g h i j k l m n o p q r s t u v w x y z 0 1 2 3 4 5 6 7 8 9
    for r in $all_named
        set -l var "__fish_helix_reg_$r"
        if set -q $var
            __fish_helix_reg_line "$r" "(named)    " "$$var"
        end
    end

    functions -e __fish_helix_reg_line

    set -a lines "$c_dim================================================================================$c_reset" ""
    printf '%s\n' $lines | $pager
    commandline -f repaint
end
