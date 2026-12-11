function __fish_helix_insert_before --description 'Helix: collapse selection to start and enter insert mode (i)'
    set -g __fish_helix_count
    if commandline --selection-start >/dev/null 2>&1
        set -l sel_start (commandline --selection-start)
        set -l sel_end (commandline --selection-end)
        set -l min_pos (math "min($sel_start, $sel_end)")
        commandline -f end-selection
        commandline -C $min_pos
    end
    set fish_bind_mode insert
    commandline -f repaint-mode
end

function __fish_helix_insert_after --description 'Helix: collapse selection to end and enter insert mode (a)'
    set -g __fish_helix_count
    set -g fish_cursor_end_mode exclusive
    set fish_bind_mode insert
    if commandline --selection-start >/dev/null 2>&1
        set -l sel_start (commandline --selection-start)
        set -l sel_end (commandline --selection-end)
        set -l min_pos (math "min($sel_start, $sel_end)")
        set -l max_pos (math "max($sel_start, $sel_end)")
        set -l buf_len (string length -- "$(commandline -b)")
        set -l target $max_pos
        if test $max_pos -eq $min_pos -a $buf_len -gt 0
            set target (math "min($buf_len, $min_pos + 1)")
        else if test "$fish_cursor_selection_mode" = exclusive -a $target -lt $buf_len
            set target (math "$target + 1")
        end
        if test $target -gt $buf_len
            set target $buf_len
        end
        commandline -f end-selection
        commandline -C $target
    else
        commandline -f forward-char
    end
    commandline -f repaint-mode
end
