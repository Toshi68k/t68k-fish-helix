function __fish_helix_goto_first_nonwhitespace --description 'Helix: goto first non-whitespace character on line (gs)'
    set -g __fish_helix_count
    if test "$fish_bind_mode" = default
        commandline -f end-selection
    end
    commandline -f beginning-of-line
    set -l line_no (commandline -L)
    set -l buf_lines (commandline -b | string split \n)
    set -l cur_line "$buf_lines[$line_no]"

    set -l trimmed (string replace -r '^\s*' '' -- "$cur_line")
    set -l indent (math (string length -- "$cur_line") - (string length -- "$trimmed"))

    set -l idx 0
    while test $idx -lt $indent
        commandline -f forward-char
        set idx (math $idx + 1)
    end
    commandline -f repaint-mode
end
