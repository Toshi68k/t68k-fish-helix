# ==============================================================================
# Helper loader (single source of truth in functions/__fish_helix_*.fish)
# Sourcing helpers here guarantees they are always available whether
# fish_helix_key_bindings.fish is sourced directly or autoloaded by fish.
# ==============================================================================
function __fish_helix_load_helpers
    set -l helpers_dir (path dirname (status current-filename))
    for helper in $helpers_dir/__fish_helix_*.fish $helpers_dir/fish_helix_cursor.fish
        source "$helper"
    end
end
__fish_helix_load_helpers
functions -e __fish_helix_load_helpers

# ==============================================================================
# Main key bindings entry point
# ==============================================================================
function fish_helix_key_bindings --description 'Helix-like modal key bindings for fish'
    if contains -- -h $argv
        or contains -- --help $argv
        echo "Usage: fish_helix_key_bindings [--no-erase] [insert|default|visual]" >&2
        return 1
    end

    set -l rebind true
    if test "$argv[1]" = --no-erase
        set rebind false
        set -e argv[1]
    else
        bind --erase --all --preset
    end

    if test "$fish_key_bindings" != fish_helix_key_bindings
        and test "$rebind" = true
        __fish_change_key_bindings fish_helix_key_bindings
    end

    set -l init_mode insert
    if contains -- "$argv[1]" insert default visual
        set init_mode $argv[1]
    end

    # Inherit shared bindings (Enter, Tab, clipboard shortcuts, arrows)
    function __fish_helix_shared
        eval "$(__fish_shared_key_bindings)"
    end
    for mode in insert default visual
        __fish_helix_shared -M $mode
    end
    functions -e __fish_helix_shared

    # --- Mode Switching ---
    set -l on_escape '
        if commandline -P
            commandline -f cancel
        else
            set -g __fish_helix_count
            set fish_bind_mode default
            if test (count (commandline --cut-at-cursor | tail -c2)) != 2
                commandline -f backward-char
            end
            commandline -f repaint-mode
        end
    '
    bind --preset -M insert escape $on_escape
    bind --preset -M insert ctrl-\[ $on_escape

    # --- Insert Mode: Deletion & Editing ---
    bind --preset -M insert backspace backward-delete-char
    bind --preset -M insert shift-backspace backward-delete-char
    bind --preset -M insert ctrl-h backward-delete-char
    bind --preset -M insert delete delete-char
    bind --preset -M insert ctrl-d delete-or-exit
    bind --preset -M insert ctrl-w backward-kill-word
    bind --preset -M insert \e\x7f backward-kill-word
    bind --preset -M insert \e\b backward-kill-word
    bind --preset -M insert ctrl-u backward-kill-line
    bind --preset -M insert ctrl-k kill-line
    bind --preset -M insert ctrl-r __fish_helix_history_search
    bind --preset -M insert up __fish_helix_up

    # Normal mode backspace, delete & navigation
    bind --preset -M default backspace 'set -g __fish_helix_count' backward-char
    bind --preset -M default delete 'set -g __fish_helix_count' delete-char
    bind --preset -M default up __fish_helix_up
    bind --preset -M default left 'set -g __fish_helix_count' end-selection backward-char repaint-mode
    bind --preset -M default right 'set -g __fish_helix_count' end-selection forward-char repaint-mode
    bind --preset -M default home 'set -g __fish_helix_count' end-selection beginning-of-line repaint-mode
    bind --preset -M default end 'set -g __fish_helix_count' end-selection end-of-line repaint-mode

    # Execute commandline from Normal mode
    bind --preset -M default -m insert enter end-selection execute
    bind --preset -M default -m insert ctrl-j end-selection execute
    bind --preset -M default -m insert ctrl-m end-selection execute
    bind --preset -M default -m insert ctrl-enter end-selection execute

    # Cancel commandline / clear
    bind --preset -M default ctrl-c 'set -g __fish_helix_count; set -e __fish_helix_prev_mode; set -e __fish_helix_register; set -e __fish_helix_surround_old; commandline -f end-selection clear-commandline repaint-mode'
    bind --preset -M default :,q exit

    # Reset repeat count & register on escape in default mode (keep selection, matching Helix normal_mode)
    bind --preset -M default escape 'set -g __fish_helix_count; set -e __fish_helix_prev_mode; set -e __fish_helix_register; set -e __fish_helix_surround_old; commandline -f repaint-mode'
    bind --preset -M default ctrl-\[ 'set -g __fish_helix_count; set -e __fish_helix_prev_mode; set -e __fish_helix_register; set -e __fish_helix_surround_old; commandline -f repaint-mode'

    # Digit counts for repeat motions (1-9, and 0 when count already started)
    for i in (seq 1 9)
        bind --preset -M default $i "__fish_helix_arg_digit $i"
    end
    bind --preset -M default 0 "if test -n \"\$__fish_helix_count\"; __fish_helix_arg_digit 0; end"

    # --- Normal Mode: Insert Transitions ---
    bind --preset -M default -m insert i __fish_helix_insert_before
    bind --preset -M default -m insert a __fish_helix_insert_after
    bind --preset -M default -m insert I 'set -g __fish_helix_count; set fish_bind_mode insert' end-selection beginning-of-line repaint-mode
    bind --preset -M default -m insert A 'set -g fish_cursor_end_mode exclusive; set -g __fish_helix_count; set fish_bind_mode insert' end-selection end-of-line repaint-mode
    bind --preset -M default -m insert o 'set -g fish_cursor_end_mode exclusive; set -g __fish_helix_count; set fish_bind_mode insert' end-selection insert-line-under repaint-mode
    bind --preset -M default -m insert O 'set -g fish_cursor_end_mode exclusive; set -g __fish_helix_count; set fish_bind_mode insert' end-selection insert-line-over repaint-mode

    # --- Normal Mode: Select / Extend Mode Transition ---
    bind --preset -M default v 'set -g __fish_helix_count; if not commandline --selection-start >/dev/null 2>&1; commandline -f begin-selection; end; set fish_bind_mode visual; commandline -f repaint-mode'

    # --- Normal Mode: Motions (In Helix, movements select/replace range!) ---
    bind --preset -M default h __fish_helix_normal_h
    bind --preset -M default l __fish_helix_normal_l
    bind --preset -M default k __fish_helix_normal_k
    bind --preset -M default j __fish_helix_normal_j
    bind --preset -M default w __fish_helix_normal_w
    bind --preset -M default b __fish_helix_normal_b
    bind --preset -M default e __fish_helix_normal_e
    bind --preset -M default W __fish_helix_normal_W
    bind --preset -M default B __fish_helix_normal_B
    bind --preset -M default E __fish_helix_normal_E

    bind --preset -M default f 'set -g __fish_helix_count' end-selection begin-selection forward-jump repaint-mode
    bind --preset -M default F 'set -g __fish_helix_count' end-selection begin-selection backward-jump repaint-mode
    bind --preset -M default t 'set -g __fish_helix_count' end-selection begin-selection forward-jump-till repaint-mode
    bind --preset -M default T 'set -g __fish_helix_count' end-selection begin-selection backward-jump-till repaint-mode

    # Enter in jump motions jumps to line bounds (Helix behavior)
    bind --preset -M default t,enter 'set -g __fish_helix_count; commandline -f end-selection begin-selection end-of-line repaint-mode'
    bind --preset -M default t,ctrl-j 'set -g __fish_helix_count; commandline -f end-selection begin-selection end-of-line repaint-mode'
    bind --preset -M default t,ctrl-m 'set -g __fish_helix_count; commandline -f end-selection begin-selection end-of-line repaint-mode'

    bind --preset -M default f,enter 'set -g __fish_helix_count; commandline -f end-selection begin-selection end-of-line repaint-mode'
    bind --preset -M default f,ctrl-j 'set -g __fish_helix_count; commandline -f end-selection begin-selection end-of-line repaint-mode'
    bind --preset -M default f,ctrl-m 'set -g __fish_helix_count; commandline -f end-selection begin-selection end-of-line repaint-mode'

    bind --preset -M default T,enter 'set -g __fish_helix_count; commandline -f end-selection begin-selection beginning-of-line repaint-mode'
    bind --preset -M default T,ctrl-j 'set -g __fish_helix_count; commandline -f end-selection begin-selection beginning-of-line repaint-mode'
    bind --preset -M default T,ctrl-m 'set -g __fish_helix_count; commandline -f end-selection begin-selection beginning-of-line repaint-mode'

    bind --preset -M default F,enter 'set -g __fish_helix_count; commandline -f end-selection begin-selection beginning-of-line repaint-mode'
    bind --preset -M default F,ctrl-j 'set -g __fish_helix_count; commandline -f end-selection begin-selection beginning-of-line repaint-mode'
    bind --preset -M default F,ctrl-m 'set -g __fish_helix_count; commandline -f end-selection begin-selection beginning-of-line repaint-mode'

    bind --preset -M default \e. 'set -g __fish_helix_count' end-selection begin-selection repeat-jump repaint-mode
    bind --preset -M default \e, 'set -g __fish_helix_count' end-selection begin-selection repeat-jump-reverse repaint-mode

    # --- Normal Mode: Selection Manipulation ---
    # x in Helix selects line (NOT vim delete char!)
    bind --preset -M default x __fish_helix_select_line
    bind --preset -M default X __fish_helix_extend_to_line_bounds
    bind --preset -M default \ex __fish_helix_shrink_to_line_bounds
    # % in Helix selects all buffer (NOT vim match bracket!)
    bind --preset -M default % 'set -g __fish_helix_count; commandline -f beginning-of-buffer begin-selection end-of-buffer repaint-mode'
    # ; collapses selection
    bind --preset -M default ';' 'set -g __fish_helix_count; commandline -f end-selection repaint-mode'
    # Alt-; flips selection direction
    bind --preset -M default \e\; 'set -g __fish_helix_count; commandline -f swap-selection-start-stop repaint-mode'
    # _ trims whitespace from selection
    bind --preset -M default _ __fish_helix_trim_selection
    # Alt+: ensures selection direction is forward
    bind --preset -M default \e: __fish_helix_ensure_forward_selection
    # J / Alt+J joins lines
    bind --preset -M default J '__fish_helix_join_lines with_space'
    bind --preset -M default \eJ '__fish_helix_join_lines no_space'

    # --- Normal Mode: Registers (") ---
    bind --preset -M default -m helix_register '"' '__fish_helix_select_register default'

    # --- Normal Mode: Changes & Deletions (Selection-First) ---
    # d deletes selection (or char under cursor if no selection)
    bind --preset -M default d __fish_helix_delete
    bind --preset -M default \ed __fish_helix_delete_noyank
    # c changes selection (or char under cursor)
    bind --preset -M default c __fish_helix_change
    bind --preset -M default \ec __fish_helix_change_noyank
    # y yanks selection (or char under cursor)
    bind --preset -M default y __fish_helix_yank

    # Pasting
    bind --preset -M default p __fish_helix_paste_after
    bind --preset -M default P __fish_helix_paste_before

    # Replace with yanked / register
    bind --preset -M default R __fish_helix_replace_with_yanked

    # Case conversions
    bind --preset -M default \~ '__fish_helix_case togglecase-selection'
    bind --preset -M default \` '__fish_helix_case downcase-selection'
    bind --preset -M default \e\` '__fish_helix_case upcase-selection'

    # Indent / Unindent
    bind --preset -M default \> __fish_helix_indent
    bind --preset -M default \< __fish_helix_unindent

    # Undo / Redo (u = undo, U = redo in Helix)
    bind --preset -M default u 'set -g __fish_helix_count' undo
    bind --preset -M default U 'set -g __fish_helix_count' redo

    # Comment toggle
    bind --preset -M default \# 'set -g __fish_helix_count; __fish_toggle_comment_commandline'

    # --- Goto Sub-Mode (g) ---
    bind --preset -M default g,h 'set -g __fish_helix_count' end-selection beginning-of-line repaint-mode
    bind --preset -M default g,l 'set -g __fish_helix_count' end-selection end-of-line repaint-mode
    bind --preset -M default g,s __fish_helix_goto_first_nonwhitespace
    bind --preset -M default g,g 'set -g __fish_helix_count' end-selection beginning-of-buffer repaint-mode
    bind --preset -M default g,e 'set -g __fish_helix_count' end-selection end-of-buffer repaint-mode
    bind --preset -M default g,t 'set -g __fish_helix_count' end-selection beginning-of-buffer repaint-mode
    bind --preset -M default g,b 'set -g __fish_helix_count' end-selection end-of-buffer repaint-mode
    bind --preset -M default g,p 'set -g __fish_helix_count' yank-pop
    bind --preset -M default g,m __fish_helix_match_bracket

    # --- Space Sub-Mode ( ) ---
    bind --preset -M default ' ',y 'set -g __fish_helix_count; fish_clipboard_copy'
    bind --preset -M default ' ',p "__fish_helix_paste_after '+'"
    bind --preset -M default ' ',P "__fish_helix_paste_before '+'"
    bind --preset -M default ' ',R __fish_helix_replace_with_clipboard
    bind --preset -M default ' ',e 'set -g __fish_helix_count; edit_command_buffer'
    bind --preset -M default ' ',f 'set -g __fish_helix_count' complete-and-search
    bind --preset -M default ' ',b __fish_helix_history_search
    bind --preset -M default ' ',c 'set -g __fish_helix_count; __fish_toggle_comment_commandline'
    bind --preset -M default ' ',\? 'set -g __fish_helix_count; __fish_helix_cheatsheet'
    bind --preset -M default ' ',h 'set -g __fish_helix_count; __fish_helix_cheatsheet'
    bind --preset -M default ' ',\" 'set -g __fish_helix_count; __fish_helix_show_registers'

    # External editor readline compatibility
    bind --preset -M default ctrl-x,ctrl-e 'set -g __fish_helix_count; edit_command_buffer'
    bind --preset -M insert ctrl-x,ctrl-e edit_command_buffer

    # --- Search / History ---
    # / and ? open interactive history search (dispatches to Atuin if enabled, otherwise native history-pager)
    bind --preset -M default / __fish_helix_history_search
    bind --preset -M default \? __fish_helix_history_search
    bind --preset -M default ctrl-r __fish_helix_history_search
    # n and N cycle through matching history commands (Helix search next/prev)
    bind --preset -M default n 'set -g __fish_helix_count' history-search-backward
    bind --preset -M default N 'set -g __fish_helix_count' history-search-forward

    # --- Character Replace Mode (r) ---
    bind --preset -M default r __fish_helix_prepare_replace

    for rmode in replace_one helix_replace_one
        bind --preset -M $rmode '' get-key '__fish_helix_execute_replace "$fish_key"; set -eg fish_key'
        bind --preset -M $rmode enter "__fish_helix_execute_replace '\n'"
        bind --preset -M $rmode ctrl-j "__fish_helix_execute_replace '\n'"
        bind --preset -M $rmode ctrl-m "__fish_helix_execute_replace '\n'"
        bind --preset -M $rmode escape __fish_helix_cancel_replace
        bind --preset -M $rmode ctrl-\[ __fish_helix_cancel_replace
        bind --preset -M $rmode ctrl-c __fish_helix_cancel_replace
    end

    # --- Register Selection Modes (") ---
    bind --preset -M helix_register '' get-key '__fish_helix_handle_register_key "$fish_key"; set -eg fish_key'
    bind --preset -M helix_register -m default escape 'set -e __fish_helix_prev_mode; set -e __fish_helix_register; set fish_bind_mode default; commandline -f repaint-mode'
    bind --preset -M helix_register -m default ctrl-\[ 'set -e __fish_helix_prev_mode; set -e __fish_helix_register; set fish_bind_mode default; commandline -f repaint-mode'
    bind --preset -M helix_register -m default ctrl-c 'set -e __fish_helix_prev_mode; set -e __fish_helix_register; set fish_bind_mode default; commandline -f repaint-mode'
    bind --preset -M helix_register -m default enter 'set -e __fish_helix_prev_mode; set -e __fish_helix_register; set fish_bind_mode default; commandline -f repaint-mode'
    bind --preset -M helix_register -m default ctrl-j 'set -e __fish_helix_prev_mode; set -e __fish_helix_register; set fish_bind_mode default; commandline -f repaint-mode'
    bind --preset -M helix_register -m default ctrl-m 'set -e __fish_helix_prev_mode; set -e __fish_helix_register; set fish_bind_mode default; commandline -f repaint-mode'

    bind --preset -M helix_register_visual '' get-key '__fish_helix_handle_register_key "$fish_key"; set -eg fish_key'
    bind --preset -M helix_register_visual -m visual escape 'set -e __fish_helix_prev_mode; set -e __fish_helix_register; set fish_bind_mode visual; commandline -f repaint-mode'
    bind --preset -M helix_register_visual -m visual ctrl-\[ 'set -e __fish_helix_prev_mode; set -e __fish_helix_register; set fish_bind_mode visual; commandline -f repaint-mode'
    bind --preset -M helix_register_visual -m visual ctrl-c 'set -e __fish_helix_prev_mode; set -e __fish_helix_register; set fish_bind_mode visual; commandline -f repaint-mode'
    bind --preset -M helix_register_visual -m visual enter 'set -e __fish_helix_prev_mode; set -e __fish_helix_register; set fish_bind_mode visual; commandline -f repaint-mode'
    bind --preset -M helix_register_visual -m visual ctrl-j 'set -e __fish_helix_prev_mode; set -e __fish_helix_register; set fish_bind_mode visual; commandline -f repaint-mode'
    bind --preset -M helix_register_visual -m visual ctrl-m 'set -e __fish_helix_prev_mode; set -e __fish_helix_register; set fish_bind_mode visual; commandline -f repaint-mode'

    # --- Match & Surround Modes (m) ---
    # mm: Match Brackets or Quotes
    bind --preset -M default m,m __fish_helix_match_bracket
    bind --preset -M visual m,m __fish_helix_match_bracket

    # Modal transitions for textobjects (mi/ma) and surround (ms/md/mr)
    bind --preset -M default -m helix_textobject_inside m,i '__fish_helix_enter_match_mode helix_textobject_inside default'
    bind --preset -M default -m helix_textobject_around m,a '__fish_helix_enter_match_mode helix_textobject_around default'
    bind --preset -M default -m helix_surround_add m,s '__fish_helix_enter_match_mode helix_surround_add default'
    bind --preset -M default -m helix_surround_delete m,d '__fish_helix_enter_match_mode helix_surround_delete default'
    bind --preset -M default -m helix_surround_replace_old m,r '__fish_helix_enter_match_mode helix_surround_replace_old default'

    bind --preset -M visual -m helix_textobject_inside m,i '__fish_helix_enter_match_mode helix_textobject_inside visual'
    bind --preset -M visual -m helix_textobject_around m,a '__fish_helix_enter_match_mode helix_textobject_around visual'
    bind --preset -M visual -m helix_surround_add m,s '__fish_helix_enter_match_mode helix_surround_add visual'
    bind --preset -M visual -m helix_surround_delete m,d '__fish_helix_enter_match_mode helix_surround_delete visual'
    bind --preset -M visual -m helix_surround_replace_old m,r '__fish_helix_enter_match_mode helix_surround_replace_old visual'

    for match_spec in \
        'helix_textobject_inside textobject_i' \
        'helix_textobject_around textobject_a' \
        'helix_surround_add add' \
        'helix_surround_delete delete' \
        'helix_surround_replace_old replace_old' \
        'helix_surround_replace_new replace_new'
        set -l parts (string split ' ' -- $match_spec)
        set -l mmode $parts[1]
        set -l maction $parts[2]

        bind --preset -M $mmode '' get-key "__fish_helix_match_dispatch $maction \"\$fish_key\"; set -eg fish_key"
        bind --preset -M $mmode escape __fish_helix_restore_match_mode
        bind --preset -M $mmode ctrl-\[ __fish_helix_restore_match_mode
        bind --preset -M $mmode ctrl-c __fish_helix_restore_match_mode
        bind --preset -M $mmode enter __fish_helix_restore_match_mode
        bind --preset -M $mmode ctrl-j __fish_helix_restore_match_mode
        bind --preset -M $mmode ctrl-m __fish_helix_restore_match_mode
    end

    # ==========================================
    # --- Select / Extend Mode (visual) ---
    # ==========================================
    # Digit counts for repeat motions in visual mode (1-9, and 0 when count already started)
    for i in (seq 1 9)
        bind --preset -M visual $i "__fish_helix_arg_digit $i"
    end
    bind --preset -M visual 0 "if test -n \"\$__fish_helix_count\"; __fish_helix_arg_digit 0; end"

    # Movements extend selection
    bind --preset -M visual h __fish_helix_visual_h
    bind --preset -M visual l __fish_helix_visual_l
    bind --preset -M visual k __fish_helix_visual_k
    bind --preset -M visual j __fish_helix_visual_j
    bind --preset -M visual w __fish_helix_visual_w
    bind --preset -M visual b __fish_helix_visual_b
    bind --preset -M visual e __fish_helix_visual_e
    bind --preset -M visual W __fish_helix_visual_W
    bind --preset -M visual B __fish_helix_visual_B
    bind --preset -M visual E __fish_helix_visual_E

    bind --preset -M visual f 'set -g __fish_helix_count' forward-jump repaint-mode
    bind --preset -M visual F 'set -g __fish_helix_count' backward-jump repaint-mode
    bind --preset -M visual t 'set -g __fish_helix_count' forward-jump-till repaint-mode
    bind --preset -M visual T 'set -g __fish_helix_count' backward-jump-till repaint-mode

    # In visual mode, Enter in jump motions extends selection to line bounds
    bind --preset -M visual t,enter 'set -g __fish_helix_count; commandline -f end-of-line repaint-mode'
    bind --preset -M visual t,ctrl-j 'set -g __fish_helix_count; commandline -f end-of-line repaint-mode'
    bind --preset -M visual t,ctrl-m 'set -g __fish_helix_count; commandline -f end-of-line repaint-mode'

    bind --preset -M visual f,enter 'set -g __fish_helix_count; commandline -f end-of-line repaint-mode'
    bind --preset -M visual f,ctrl-j 'set -g __fish_helix_count; commandline -f end-of-line repaint-mode'
    bind --preset -M visual f,ctrl-m 'set -g __fish_helix_count; commandline -f end-of-line repaint-mode'

    bind --preset -M visual T,enter 'set -g __fish_helix_count; commandline -f beginning-of-line repaint-mode'
    bind --preset -M visual T,ctrl-j 'set -g __fish_helix_count; commandline -f beginning-of-line repaint-mode'
    bind --preset -M visual T,ctrl-m 'set -g __fish_helix_count; commandline -f beginning-of-line repaint-mode'

    bind --preset -M visual F,enter 'set -g __fish_helix_count; commandline -f beginning-of-line repaint-mode'
    bind --preset -M visual F,ctrl-j 'set -g __fish_helix_count; commandline -f beginning-of-line repaint-mode'
    bind --preset -M visual F,ctrl-m 'set -g __fish_helix_count; commandline -f beginning-of-line repaint-mode'

    bind --preset -M visual \e. 'set -g __fish_helix_count' repeat-jump repaint-mode
    bind --preset -M visual \e, 'set -g __fish_helix_count' repeat-jump-reverse repaint-mode

    bind --preset -M visual g,h 'set -g __fish_helix_count' beginning-of-line repaint-mode
    bind --preset -M visual g,l 'set -g __fish_helix_count' end-of-line repaint-mode
    bind --preset -M visual g,s __fish_helix_goto_first_nonwhitespace
    bind --preset -M visual g,g 'set -g __fish_helix_count' beginning-of-buffer repaint-mode
    bind --preset -M visual g,e 'set -g __fish_helix_count' end-of-buffer repaint-mode
    bind --preset -M visual g,t 'set -g __fish_helix_count' beginning-of-buffer repaint-mode
    bind --preset -M visual g,b 'set -g __fish_helix_count' end-of-buffer repaint-mode
    bind --preset -M visual g,m __fish_helix_match_bracket

    # Selection manipulation in visual mode
    bind --preset -M visual -m helix_register_visual '"' '__fish_helix_select_register visual'
    bind --preset -M visual x __fish_helix_select_line
    bind --preset -M visual X __fish_helix_extend_to_line_bounds
    bind --preset -M visual \ex __fish_helix_shrink_to_line_bounds
    bind --preset -M visual % 'set -g __fish_helix_count; commandline -f beginning-of-buffer begin-selection end-of-buffer repaint-mode'
    bind --preset -M visual ';' 'set -g __fish_helix_count; set -e __fish_helix_prev_mode; set -e __fish_helix_register; set -e __fish_helix_surround_old; commandline -f end-selection repaint-mode'
    bind --preset -M visual \e\; 'set -g __fish_helix_count; commandline -f swap-selection-start-stop repaint-mode'
    bind --preset -M visual _ __fish_helix_trim_selection
    bind --preset -M visual \e: __fish_helix_ensure_forward_selection
    bind --preset -M visual J '__fish_helix_join_lines with_space'
    bind --preset -M visual \eJ '__fish_helix_join_lines no_space'
    bind --preset -M visual r __fish_helix_prepare_replace
    bind --preset -M visual v 'set -g __fish_helix_count; set -e __fish_helix_prev_mode; set -e __fish_helix_register; set -e __fish_helix_surround_old; set fish_bind_mode default; commandline -f repaint-mode'
    bind --preset -M visual escape 'set -g __fish_helix_count; set -e __fish_helix_prev_mode; set -e __fish_helix_register; set -e __fish_helix_surround_old; set fish_bind_mode default; commandline -f repaint-mode'
    bind --preset -M visual ctrl-\[ 'set -g __fish_helix_count; set -e __fish_helix_prev_mode; set -e __fish_helix_register; set -e __fish_helix_surround_old; set fish_bind_mode default; commandline -f repaint-mode'
    bind --preset -M visual -m default ctrl-c 'set -g __fish_helix_count; set -e __fish_helix_prev_mode; set -e __fish_helix_register; set -e __fish_helix_surround_old; set fish_bind_mode default; commandline -f end-selection clear-commandline repaint-mode'
    bind --preset -M visual -m insert enter end-selection execute
    bind --preset -M visual -m insert ctrl-j end-selection execute
    bind --preset -M visual -m insert ctrl-m end-selection execute
    bind --preset -M visual -m insert ctrl-enter end-selection execute

    # Insert mode transitions from visual mode (Helix: i/a/I/A/o/O collapse selection and enter insert)
    bind --preset -M visual -m insert i __fish_helix_insert_before
    bind --preset -M visual -m insert a __fish_helix_insert_after
    bind --preset -M visual -m insert I 'set -g __fish_helix_count; set fish_bind_mode insert' end-selection beginning-of-line repaint-mode
    bind --preset -M visual -m insert A 'set -g fish_cursor_end_mode exclusive; set -g __fish_helix_count; set fish_bind_mode insert' end-selection end-of-line repaint-mode
    bind --preset -M visual -m insert o 'set -g fish_cursor_end_mode exclusive; set -g __fish_helix_count; set fish_bind_mode insert' end-selection insert-line-under repaint-mode
    bind --preset -M visual -m insert O 'set -g fish_cursor_end_mode exclusive; set -g __fish_helix_count; set fish_bind_mode insert' end-selection insert-line-over repaint-mode

    # Actions on selection
    bind --preset -M visual -m default d '__fish_helix_delete # kill-selection'
    bind --preset -M visual \ed '__fish_helix_delete_noyank; set fish_bind_mode default'
    bind --preset -M visual -m insert c '__fish_helix_change # kill-selection'
    bind --preset -M visual \ec '__fish_helix_change_noyank; set fish_bind_mode insert'
    bind --preset -M visual y __fish_helix_yank
    bind --preset -M visual p __fish_helix_paste_after
    bind --preset -M visual P __fish_helix_paste_before
    bind --preset -M visual R __fish_helix_replace_with_yanked

    bind --preset -M visual \~ '__fish_helix_case togglecase-selection'
    bind --preset -M visual \` '__fish_helix_case downcase-selection'
    bind --preset -M visual \e\` '__fish_helix_case upcase-selection'

    # Indent / Unindent in visual mode
    bind --preset -M visual \> __fish_helix_indent
    bind --preset -M visual \< __fish_helix_unindent

    bind --preset -M visual u 'set -g __fish_helix_count' undo
    bind --preset -M visual U 'set -g __fish_helix_count' redo

    # Search / History in visual mode
    bind --preset -M visual / 'commandline -f end-selection repaint-mode; __fish_helix_history_search'
    bind --preset -M visual \? 'commandline -f end-selection repaint-mode; __fish_helix_history_search'
    bind --preset -M visual ctrl-r 'commandline -f end-selection repaint-mode; __fish_helix_history_search'
    bind --preset -M visual ' ',b 'commandline -f end-selection repaint-mode; __fish_helix_history_search'
    bind --preset -M visual -m default n 'set -g __fish_helix_count' end-selection history-search-backward repaint-mode
    bind --preset -M visual -m default N 'set -g __fish_helix_count' end-selection history-search-forward repaint-mode

    bind --preset -M visual ' ',y 'set -g __fish_helix_count; fish_clipboard_copy; set fish_bind_mode default; commandline -f repaint-mode'
    bind --preset -M visual ' ',p "__fish_helix_paste_after '+'"
    bind --preset -M visual ' ',P "__fish_helix_paste_before '+'"
    bind --preset -M visual ' ',R __fish_helix_replace_with_clipboard
    bind --preset -M visual ' ',e 'set -g __fish_helix_count; edit_command_buffer'
    bind --preset -M visual ctrl-x,ctrl-e 'set -g __fish_helix_count; edit_command_buffer'
    bind --preset -M visual ' ',\? 'set -g __fish_helix_count; __fish_helix_cheatsheet'
    bind --preset -M visual ' ',h 'set -g __fish_helix_count; __fish_helix_cheatsheet'
    bind --preset -M visual ' ',\" 'set -g __fish_helix_count; __fish_helix_show_registers'
    bind --preset -M visual \# 'set -g __fish_helix_count; __fish_toggle_comment_commandline'

    # Setup cursor shape
    fish_helix_cursor
    set -g fish_cursor_selection_mode inclusive

    function __fish_helix_key_bindings_on_mode_change --on-variable fish_bind_mode
        switch $fish_bind_mode
            case insert replace_one helix_replace_one
                set -g fish_cursor_end_mode exclusive
                set -g __fish_helix_count
            case '*'
                set -g fish_cursor_end_mode inclusive
        end
    end

    function __fish_helix_key_bindings_remove_handlers --on-variable __fish_active_key_bindings
        functions --erase __fish_helix_key_bindings_remove_handlers
        functions --erase __fish_helix_key_bindings_on_mode_change
        if functions -q __fish_helix_cursor
            __fish_helix_cursor fish_cursor_default
        end
        functions --erase __fish_helix_cursor
        functions --erase __fish_helix_cursor_handle
        functions --erase __fish_helix_cursor_handle_preexec
        set -e -g fish_cursor_end_mode
        set -e -g fish_cursor_selection_mode
    end

    set fish_bind_mode $init_mode
end
