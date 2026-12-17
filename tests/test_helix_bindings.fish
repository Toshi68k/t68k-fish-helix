#!/usr/bin/env fish
# Test suite for t68k-fish-helix

set -l script_path (status filename)
set -l test_dir (path dirname (path resolve $script_path))
set -l plugin_dir (path dirname $test_dir)

set -g passed 0
set -g failed 0

function assert_equal --argument-names actual expected message
    if test "$actual" = "$expected"
        set -g passed (math $passed + 1)
        set_color green
        echo "  ✓ PASS: $message"
        set_color normal
    else
        set -g failed (math $failed + 1)
        set_color red
        echo "  ✗ FAIL: $message"
        echo "    Expected: '$expected'"
        echo "    Actual:   '$actual'"
        set_color normal
    end
end

function assert_contains --argument-names haystack needle message
    if string match -q "*$needle*" -- "$haystack"
        set -g passed (math $passed + 1)
        set_color green
        echo "  ✓ PASS: $message"
        set_color normal
    else
        set -g failed (math $failed + 1)
        set_color red
        echo "  ✗ FAIL: $message"
        echo "    String did not contain '$needle'"
        echo "    Actual string: '$haystack'"
        set_color normal
    end
end

echo "=== Testing t68k-fish-helix Keybindings & Helix Authenticity ==="
echo

# 1. Source all plugin functions
for f in $plugin_dir/functions/*.fish
    source $f
end
source $plugin_dir/conf.d/t68k_fish_helix.fish

# 2. Activate keybindings
fish_helix_key_bindings default

# 3. Verify Helix vs Vim Differences
echo "--- Testing Core Helix Philosophy vs Vim Regressions ---"

# x MUST select line in Helix, NEVER delete character like Vim
set -l bind_x (bind -M default x | string trim)
assert_contains "$bind_x" "__fish_helix_select_line" "x in normal mode selects line (Helix), NOT delete-char (Vim)"

# % MUST select buffer in Helix, NEVER jump bracket like Vim
set -l bind_percent (bind -M default % | string trim)
assert_contains "$bind_percent" "begin-selection" "% in normal mode selects buffer (Helix), NOT jump bracket (Vim)"

# mm jumps matching bracket in Helix (Vim uses %)
set -l bind_mm (bind -M default m,m | string trim)
assert_contains "$bind_mm" "__fish_helix_match_bracket" "mm in normal mode jumps matching bracket (Helix)"

# Undo / Redo: u is undo, U is redo (Helix)
set -l bind_u (bind -M default u | string trim)
assert_contains "$bind_u" "undo" "u is undo"
set -l bind_U (bind -M default U | string trim)
assert_contains "$bind_U" "redo" "U is redo (Helix), NOT vim Ctrl-r"

# Selection collapse: ; collapses selection in Helix
set -l bind_semi (bind -M default ';' | string trim)
assert_contains "$bind_semi" "end-selection" "; collapses selection (Helix)"

# Selection flip: Alt-; flips selection direction in Helix
set -l bind_alt_semi (bind -M default \e\; | string trim)
assert_contains "$bind_alt_semi" "swap-selection-start-stop" "Alt-; swaps selection head and anchor (Helix)"

# Goto mode: gh is line start, gl is line end (Helix)
set -l bind_gh (bind -M default g,h | string trim)
assert_contains "$bind_gh" "beginning-of-line" "gh goes to line start (Helix)"

set -l bind_gl (bind -M default g,l | string trim)
assert_contains "$bind_gl" "__fish_helix_goto_line_end" "gl goes to line end (Helix)"

set -l bind_gs (bind -M default g,s | string trim)
assert_contains "$bind_gs" "__fish_helix_goto_first_nonwhitespace" "gs goes to first non-whitespace (Helix)"

set -l bind_gg (bind -M default g,g | string trim)
assert_contains "$bind_gg" "beginning-of-buffer" "gg goes to start of buffer (Helix)"

set -l bind_ge (bind -M default g,e | string trim)
assert_contains "$bind_ge" "end-of-buffer" "ge goes to end of buffer (Helix)"

# Replace with yanked: R
set -l bind_R (bind -M default R | string trim)
assert_contains "$bind_R" "__fish_helix_replace_with_yanked" "R replaces with yanked text (Helix)"

# Selection-first delete (d) and change (c)
set -l bind_d (bind -M default d | string trim)
assert_contains "$bind_d" "__fish_helix_delete" "d operates on selection/char (Helix selection-first)"

set -l bind_c (bind -M default c | string trim)
assert_contains "$bind_c" "__fish_helix_change" "c changes selection/char into insert mode (Helix)"

# Space mode bindings
set -l bind_sp_y (bind -M default ' ',y | string trim)
assert_contains "$bind_sp_y" "fish_clipboard_copy" "<space>y copies to clipboard (Helix Space mode)"

set -l bind_sp_p (bind -M default ' ',p | string trim)
assert_contains "$bind_sp_p" "__fish_helix_paste_after '+'" "<space>p pastes from clipboard (Helix Space mode)"

# Search / History in Normal mode
set -l bind_slash (bind -M default / | string trim)
assert_contains "$bind_slash" "__fish_helix_history_search" "/ in normal mode invokes history search dispatcher"

set -l bind_qmark (bind -M default \? | string trim)
assert_contains "$bind_qmark" "__fish_helix_history_search" "? in normal mode invokes history search dispatcher"

set -l bind_ctrl_r (bind -M default ctrl-r | string trim)
assert_contains "$bind_ctrl_r" "__fish_helix_history_search" "Ctrl-r in normal mode invokes history search dispatcher"

set -l bind_sp_b (bind -M default ' ',b | string trim)
assert_contains "$bind_sp_b" "__fish_helix_history_search" "<space>b in normal mode invokes history search dispatcher"

set -l bind_n (bind -M default n | string trim)
assert_contains "$bind_n" "history-search-backward" "n in normal mode searches history backward (Helix search_next)"

set -l bind_N (bind -M default N | string trim)
assert_contains "$bind_N" "history-search-forward" "N in normal mode searches history forward (Helix search_prev)"

# Insert mode history search (Ctrl-r) & Up arrow
set -l bind_ins_ctrl_r (bind -M insert ctrl-r | string trim)
assert_contains "$bind_ins_ctrl_r" "__fish_helix_history_search" "Ctrl-r in insert mode invokes history search dispatcher"

set -l bind_ins_up (bind -M insert up | string trim)
assert_contains "$bind_ins_up" "__fish_helix_up" "Up in insert mode invokes up dispatcher"

set -l bind_def_down (bind -M default down | string trim)
assert_contains "$bind_def_down" "end-selection" "Down in normal mode collapses selection"
assert_contains "$bind_def_down" "down-or-search" "Down in normal mode runs down-or-search"

# Insert mode transitions
set -l bind_i (bind -M default i | string trim)
assert_contains "$bind_i" "-m insert" "i transitions mode to insert"
assert_contains "$bind_i" "__fish_helix_insert_before" "i uses __fish_helix_insert_before"

set -l bind_a (bind -M default a | string trim)
assert_contains "$bind_a" "-m insert" "a transitions mode to insert"
assert_contains "$bind_a" "__fish_helix_insert_after" "a uses __fish_helix_insert_after"

set -l bind_I (bind -M default I | string trim)
assert_contains "$bind_I" "__fish_helix_goto_first_nonwhitespace" "I inserts at first non-whitespace character"
assert_contains "$bind_I" "-m insert" "I transitions mode to insert"
assert_contains "$bind_I" "end-selection" "I collapses active selection"

set -l bind_A (bind -M default A | string trim)
assert_contains "$bind_A" "end-of-line" "A inserts at end of line"
assert_contains "$bind_A" "-m insert" "A transitions mode to insert"
assert_contains "$bind_A" "exclusive" "A sets fish_cursor_end_mode exclusive so it appends after last character"
assert_contains "$bind_A" "end-selection" "A collapses active selection"

set -l bind_o (bind -M default o | string trim)
assert_contains "$bind_o" "insert-line-under" "o opens line below"
assert_contains "$bind_o" "exclusive" "o sets fish_cursor_end_mode exclusive"
assert_contains "$bind_o" "end-selection" "o collapses active selection"

set -l bind_O (bind -M default O | string trim)
assert_contains "$bind_O" "insert-line-over" "O opens line above"
assert_contains "$bind_O" "exclusive" "O sets fish_cursor_end_mode exclusive"
assert_contains "$bind_O" "end-selection" "O collapses active selection"

# Visual (Select) mode insert transitions
set -l bind_vis_A (bind -M visual A | string trim)
assert_contains "$bind_vis_A" "end-of-line" "Visual A moves to end of line"
assert_contains "$bind_vis_A" "-m insert" "Visual A enters insert mode"
assert_contains "$bind_vis_A" "exclusive" "Visual A sets cursor end mode exclusive"
assert_contains "$bind_vis_A" "end-selection" "Visual A collapses selection"

set -l bind_vis_I (bind -M visual I | string trim)
assert_contains "$bind_vis_I" "__fish_helix_goto_first_nonwhitespace" "Visual I moves to first non-whitespace character"
assert_contains "$bind_vis_I" "-m insert" "Visual I enters insert mode"
assert_contains "$bind_vis_I" "end-selection" "Visual I collapses selection"

set -l bind_vis_i (bind -M visual i | string trim)
assert_contains "$bind_vis_i" "-m insert" "Visual i enters insert mode"
assert_contains "$bind_vis_i" "__fish_helix_insert_before" "Visual i uses __fish_helix_insert_before"

set -l bind_vis_a (bind -M visual a | string trim)
assert_contains "$bind_vis_a" "-m insert" "Visual a enters insert mode"
assert_contains "$bind_vis_a" "__fish_helix_insert_after" "Visual a uses __fish_helix_insert_after"

set -l bind_vis_o (bind -M visual o | string trim)
assert_contains "$bind_vis_o" "insert-line-under" "Visual o opens line below"
assert_contains "$bind_vis_o" "-m insert" "Visual o enters insert mode"
assert_contains "$bind_vis_o" "end-selection" "Visual o collapses selection"

set -l bind_vis_O (bind -M visual O | string trim)
assert_contains "$bind_vis_O" "insert-line-over" "Visual O opens line above"
assert_contains "$bind_vis_O" "-m insert" "Visual O enters insert mode"
assert_contains "$bind_vis_O" "end-selection" "Visual O collapses selection"

# Insert mode deletion keys
set -l bind_bs (bind -M insert backspace | string trim)
assert_contains "$bind_bs" "backward-delete-char" "backspace in insert mode deletes char backward"

set -l bind_del (bind -M insert delete | string trim)
assert_contains "$bind_del" "delete-char" "delete in insert mode deletes char forward"

set -l bind_cw (bind -M insert ctrl-w | string trim)
assert_contains "$bind_cw" "backward-kill-word" "ctrl-w in insert mode deletes word backward"

set -l bind_cu (bind -M insert ctrl-u | string trim)
assert_contains "$bind_cu" "backward-kill-line" "ctrl-u in insert mode deletes line backward"

# Word motions in Normal mode (Helix: motions select/replace the range!)
set -l bind_w (bind -M default w | string trim)
assert_contains "$bind_w" "__fish_helix_normal_w" "w in normal mode selects next word (Helix)"

set -l bind_b (bind -M default b | string trim)
assert_contains "$bind_b" "__fish_helix_normal_b" "b in normal mode selects previous word (Helix)"

set -l bind_e (bind -M default e | string trim)
assert_contains "$bind_e" "__fish_helix_normal_e" "e in normal mode selects to word end (Helix)"

# Char motions in Normal mode (Helix: collapse selection and move)
set -l bind_h (bind -M default h | string trim)
assert_contains "$bind_h" "__fish_helix_normal_h" "h in normal mode collapses selection and moves left (Helix)"

set -l bind_l (bind -M default l | string trim)
assert_contains "$bind_l" "__fish_helix_normal_l" "l in normal mode collapses selection and moves right (Helix)"

set -l bind_k (bind -M default k | string trim)
assert_contains "$bind_k" "__fish_helix_normal_k" "k in normal mode collapses selection and moves up (Helix)"

set -l bind_j (bind -M default j | string trim)
assert_contains "$bind_j" "__fish_helix_normal_j" "j in normal mode collapses selection and moves down (Helix)"

# Verify k and j execution does not throw 'Unknown input function' error
set -l exec_output (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    fish_helix_key_bindings default
    __fish_helix_normal_k
    __fish_helix_normal_j
" 2>&1)
set -l err_match (string match "*Unknown input function*" -- "$exec_output")
assert_equal "$err_match" "" "Executing normal mode k and j does not trigger Unknown input function error"

# Indent / Unindent
set -l bind_indent (bind -M default \> | string trim)
assert_contains "$bind_indent" "__fish_helix_indent" "> indents line"

set -l bind_unindent (bind -M default \< | string trim)
assert_contains "$bind_unindent" "__fish_helix_unindent" "< unindents line"

# Multi-line indent/unindent with flag-like lines
set -l multiline_indent_res (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'ls \\\n-l'
    commandline -C 5
    __fish_helix_indent
    commandline -b
" 2>&1 | string match "*ls*-l*" | string length)
if test -n "$multiline_indent_res" -a "$multiline_indent_res" -gt 0
    set -g passed (math $passed + 1)
    set_color green
    echo "  ✓ PASS: Indenting multi-line commands with leading flags succeeds without option errors"
    set_color normal
else
    set -g failed (math $failed + 1)
    set_color red
    echo "  ✗ FAIL: Indenting multi-line commands with leading flags failed"
    set_color normal
end

# 4. Verify Visual (Select / Extend) Mode bindings
echo
echo "--- Testing Select / Extend Mode (visual) ---"
set -l bind_vis_d (bind -M visual d | string trim)
assert_contains "$bind_vis_d" "__fish_helix_delete" "d in visual mode uses __fish_helix_delete"

set -l bind_vis_c (bind -M visual c | string trim)
assert_contains "$bind_vis_c" "__fish_helix_change" "c in visual mode uses __fish_helix_change"

set -l bind_vis_semi (bind -M visual ';' | string trim)
assert_contains "$bind_vis_semi" "end-selection" "; in visual mode collapses selection"

set -l bind_vis_gh (bind -M visual g,h | string trim)
assert_contains "$bind_vis_gh" "beginning-of-line" "gh in visual mode extends to line start"

set -l bind_vis_gl (bind -M visual g,l | string trim)
assert_contains "$bind_vis_gl" "__fish_helix_goto_line_end" "gl in visual mode extends to line end"

# Jump motions in visual mode (t/f via helix_jump minor mode)
set -l bind_vis_t (bind -M visual t | string trim)
assert_contains "$bind_vis_t" "__fish_helix_prepare_jump t" "t in visual mode invokes __fish_helix_prepare_jump t"

set -l bind_jump_enter (bind -M helix_jump enter | string trim)
assert_contains "$bind_jump_enter" "__fish_helix_execute_jump enter" "enter in helix_jump jumps to line end/start"

# Search / History in visual mode
set -l bind_vis_slash (bind -M visual / | string trim)
assert_contains "$bind_vis_slash" "__fish_helix_history_search" "/ in visual mode invokes history search dispatcher"
assert_contains "$bind_vis_slash" "end-selection" "/ in visual mode collapses selection"

set -l bind_vis_qmark (bind -M visual \? | string trim)
assert_contains "$bind_vis_qmark" "__fish_helix_history_search" "? in visual mode invokes history search dispatcher"
assert_contains "$bind_vis_qmark" "end-selection" "? in visual mode collapses selection"

set -l bind_vis_ctrl_r (bind -M visual ctrl-r | string trim)
assert_contains "$bind_vis_ctrl_r" "__fish_helix_history_search" "Ctrl-r in visual mode invokes history search dispatcher"
assert_contains "$bind_vis_ctrl_r" "end-selection" "Ctrl-r in visual mode collapses selection"

set -l bind_vis_sp_b (bind -M visual ' ',b | string trim)
assert_contains "$bind_vis_sp_b" "__fish_helix_history_search" "<space>b in visual mode invokes history search dispatcher"
assert_contains "$bind_vis_sp_b" "end-selection" "<space>b in visual mode collapses selection"

set -l bind_vis_n (bind -M visual n | string trim)
assert_contains "$bind_vis_n" "history-search-backward" "n in visual mode searches history backward"

set -l bind_vis_N (bind -M visual N | string trim)
assert_contains "$bind_vis_N" "history-search-forward" "N in visual mode searches history forward"

# 5. Verify Mode Prompt
echo
echo "--- Testing Mode Prompt ---"
set -g fish_key_bindings fish_helix_key_bindings
set -g fish_helix_show_mode_prompt true

set -g fish_bind_mode default
set -l prompt_norm (fish_helix_mode_prompt | string trim)
assert_contains "$prompt_norm" "[NOR]" "Normal mode displays [NOR]"

set -g fish_bind_mode insert
set -l prompt_ins (fish_helix_mode_prompt | string trim)
assert_contains "$prompt_ins" "[INS]" "Insert mode displays [INS]"

set -g fish_bind_mode visual
set -l prompt_sel (fish_helix_mode_prompt | string trim)
assert_contains "$prompt_sel" "[SEL]" "Select mode displays [SEL]"

set -g fish_bind_mode replace_one
set -l prompt_rep (fish_helix_mode_prompt | string trim)
assert_contains "$prompt_rep" "[REP]" "Replace mode (replace_one) displays [REP]"

set -g fish_bind_mode helix_replace_one
set -l prompt_rep_legacy (fish_helix_mode_prompt | string trim)
assert_contains "$prompt_rep_legacy" "[REP]" "Replace mode legacy (helix_replace_one) displays [REP]"

set -g fish_bind_mode helix_register
set -l prompt_reg (fish_helix_mode_prompt | string trim)
assert_contains "$prompt_reg" "[REG]" "Register mode (helix_register) displays [REG]"

# Test disabling prompt output (e.g. for Tide / Starship)
set -g fish_helix_show_mode_prompt false
set -l prompt_disabled (fish_helix_mode_prompt | string trim)
assert_equal "$prompt_disabled" "" "Prompt output is empty when fish_helix_show_mode_prompt is false"
set -g fish_helix_show_mode_prompt true

# 6. Verify Helper Logic
echo
echo "--- Testing Helper Functions ---"
set -l pair_paren (__fish_helix_get_surround_pair '(')
assert_equal "$pair_paren[1]" "(" "Surround open paren"
assert_equal "$pair_paren[2]" ")" "Surround close paren"

set -l pair_quote (__fish_helix_get_surround_pair '"')
assert_equal "$pair_quote[1]" '"' "Surround open quote"
assert_equal "$pair_quote[2]" '"' "Surround close quote"

# Count consumption
set -g __fish_helix_count "12"
set -l consumed (__fish_helix_consume_count)
assert_equal "$consumed" "12" "Count accumulation consumed correctly"
assert_equal "$__fish_helix_count" "" "Count reset after consumption"

# 7. Verify Atuin & History Search Integration
echo
echo "--- Testing Atuin & History Search Integration ---"

# Atuin enable check
set -l orig_atuin $fish_helix_atuin
set -g fish_helix_atuin false
set -l disabled_res 0
if not __fish_helix_is_atuin_enabled
    set disabled_res 1
end
assert_equal "$disabled_res" "1" "fish_helix_atuin=false correctly disables atuin"

set -g fish_helix_atuin true
set -l stubbed_atuin_search 0
if not functions -q _atuin_search; and not type -q atuin
    function _atuin_search; end
    set stubbed_atuin_search 1
end
set -l enabled_res 0
if __fish_helix_is_atuin_enabled
    set enabled_res 1
end
if test $stubbed_atuin_search -eq 1
    functions -e _atuin_search
end
assert_equal "$enabled_res" "1" "fish_helix_atuin=true enables atuin when binary or function present"

# Atuin keymap mode spoofing (default mode -> vim-normal, insert mode -> vim-insert)
set -l spoof_res (fish --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    set -g fish_key_bindings fish_helix_key_bindings
    set -g fish_bind_mode default
    function _atuin_search
        set -l keymap_mode
        switch \$fish_key_bindings
            case fish_vi_key_bindings fish_hybrid_key_bindings
                switch \$fish_bind_mode
                    case default
                        set keymap_mode vim-normal
                    case insert
                        set keymap_mode vim-insert
                end
            case '*'
                set keymap_mode emacs
        end
        echo \$keymap_mode
    end
    __fish_helix_atuin_search
" 2>&1 | string trim)
assert_equal "$spoof_res" "vim-normal" "Atuin search receives vim-normal mode in default mode"

set -l spoof_res_ins (fish --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    set -g fish_key_bindings fish_helix_key_bindings
    set -g fish_bind_mode insert
    function _atuin_search
        set -l keymap_mode
        switch \$fish_key_bindings
            case fish_vi_key_bindings fish_hybrid_key_bindings
                switch \$fish_bind_mode
                    case default
                        set keymap_mode vim-normal
                    case insert
                        set keymap_mode vim-insert
                end
            case '*'
                set keymap_mode emacs
        end
        echo \$keymap_mode
    end
    __fish_helix_atuin_search
" 2>&1 | string trim)
assert_equal "$spoof_res_ins" "vim-insert" "Atuin search receives vim-insert mode in insert mode"

# Restore original atuin setting
set -g fish_helix_atuin $orig_atuin

# 8. Verify Match Mode Extensions (Textobjects & Surround Delete/Replace)
echo
echo "--- Testing Match Mode Extensions (Textobjects & Surround) ---"

# Modal entry bindings in default and visual modes
set -l bind_mi_def (bind -M default m,i | string trim)
assert_contains "$bind_mi_def" "__fish_helix_enter_match_mode helix_textobject_inside default" "mi in normal mode enters helix_textobject_inside"

set -l bind_ma_def (bind -M default m,a | string trim)
assert_contains "$bind_ma_def" "__fish_helix_enter_match_mode helix_textobject_around default" "ma in normal mode enters helix_textobject_around"

set -l bind_md_def (bind -M default m,d | string trim)
assert_contains "$bind_md_def" "__fish_helix_enter_match_mode helix_surround_delete default" "md in normal mode enters helix_surround_delete"

set -l bind_ms_def (bind -M default m,s | string trim)
assert_contains "$bind_ms_def" "__fish_helix_enter_match_mode helix_surround_add default" "ms in normal mode enters helix_surround_add"

set -l bind_mr_def (bind -M default m,r | string trim)
assert_contains "$bind_mr_def" "__fish_helix_enter_match_mode helix_surround_replace_old default" "mr in normal mode enters helix_surround_replace_old"

set -l bind_mi_vis (bind -M visual m,i | string trim)
assert_contains "$bind_mi_vis" "__fish_helix_enter_match_mode helix_textobject_inside visual" "mi in visual mode enters helix_textobject_inside"

set -l bind_ma_vis (bind -M visual m,a | string trim)
assert_contains "$bind_ma_vis" "__fish_helix_enter_match_mode helix_textobject_around visual" "ma in visual mode enters helix_textobject_around"

set -l bind_md_vis (bind -M visual m,d | string trim)
assert_contains "$bind_md_vis" "__fish_helix_enter_match_mode helix_surround_delete visual" "md in visual mode enters helix_surround_delete"

set -l bind_ms_vis (bind -M visual m,s | string trim)
assert_contains "$bind_ms_vis" "__fish_helix_enter_match_mode helix_surround_add visual" "ms in visual mode enters helix_surround_add"

set -l bind_mr_vis (bind -M visual m,r | string trim)
assert_contains "$bind_mr_vis" "__fish_helix_enter_match_mode helix_surround_replace_old visual" "mr in visual mode enters helix_surround_replace_old"

# Wildcard get-key dispatch bindings in minor match/surround modes
for pair in \
    "helix_textobject_inside textobject_i" \
    "helix_textobject_around textobject_a" \
    "helix_surround_add add" \
    "helix_surround_delete delete" \
    "helix_surround_replace_old replace_old" \
    "helix_surround_replace_new replace_new"
    set -l p (string split ' ' -- $pair)
    set -l bind_wild (bind -M $p[1] '' | string trim)
    assert_contains "$bind_wild" "get-key" "$p[1] wildcard uses get-key"
    assert_contains "$bind_wild" "__fish_helix_match_dispatch $p[2]" "$p[1] wildcard dispatches $p[2]"
end

# Helper: __fish_helix_get_surround_pair with aliases (b, r, B)
set -l pair_b (__fish_helix_get_surround_pair 'b')
assert_equal "$pair_b[1]" "(" "b resolves to ("
assert_equal "$pair_b[2]" ")" "b resolves to )"

set -l pair_r (__fish_helix_get_surround_pair 'r')
assert_equal "$pair_r[1]" "[" "r resolves to ["
assert_equal "$pair_r[2]" "]" "r resolves to ]"

set -l pair_B (__fish_helix_get_surround_pair 'B')
assert_equal "$pair_B[1]" "{" "B resolves to {"
assert_equal "$pair_B[2]" "}" "B resolves to }"

# Helper: __fish_helix_find_pair
set -l quote_pair (__fish_helix_find_pair '"' 'git commit -m "initial commit"' 18)
assert_equal "$quote_pair[1]" "14" "find_pair double quote open index"
assert_equal "$quote_pair[2]" "29" "find_pair double quote close index"

set -l paren_nested (__fish_helix_find_pair '(' 'echo (math (expr 1 + 2))' 18)
assert_equal "$paren_nested[1]" "11" "find_pair nested paren inner open index"
assert_equal "$paren_nested[2]" "22" "find_pair nested paren inner close index"

# Helper: __fish_helix_find_word_bounds
set -l word_bounds_in (__fish_helix_find_word_bounds 'w' 'i' 'git commit -m "initial"' 6)
assert_equal "$word_bounds_in[1]" "4" "find_word_bounds commit start"
assert_equal "$word_bounds_in[2]" "10" "find_word_bounds commit end"

set -l word_bounds_ar (__fish_helix_find_word_bounds 'w' 'a' 'git commit -m "initial"' 6)
assert_equal "$word_bounds_ar[1]" "4" "find_word_bounds commit around start"
assert_equal "$word_bounds_ar[2]" "11" "find_word_bounds commit around end (with space)"

# Interactive execution tests: Surround Delete
set -l test_del_res (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'git commit -m \"initial commit\"'
    commandline -C 18
    __fish_helix_surround_delete '\"'
    commandline -b
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_del_res" 'git commit -m initial commit' "Surround delete removes double quotes"

set -l test_del_paren (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'echo (pwd)'
    commandline -C 7
    __fish_helix_surround_delete '('
    commandline -b
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_del_paren" 'echo pwd' "Surround delete removes parentheses"

# Interactive execution tests: Surround Replace
set -l test_rep_res (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'echo \"hello world\"'
    commandline -C 7
    set -g __fish_helix_surround_old '\"'
    __fish_helix_surround_replace \"'\"
    commandline -b
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_rep_res" "echo 'hello world'" "Surround replace converts double quotes to single quotes"

set -l test_rep_paren (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'echo (pwd)'
    commandline -C 7
    set -g __fish_helix_surround_old 'b'
    __fish_helix_surround_replace 'r'
    commandline -b
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_rep_paren" 'echo [pwd]' "Surround replace converts parens (b) to square brackets (r)"

# Interactive execution tests: Textobject selection
set -l test_to_mode (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'echo \"hello world\"'
    commandline -C 7
    __fish_helix_textobject i '\"'
    echo \$fish_bind_mode
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_to_mode" "default" "Textobject selection in default mode keeps default mode"

set -l test_to_vis_mode (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'echo \"hello world\"'
    commandline -C 7
    __fish_helix_enter_match_mode helix_textobject_inside visual
    __fish_helix_textobject i '\"'
    echo \$fish_bind_mode
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_to_vis_mode" "visual" "Textobject selection in visual mode preserves visual mode"

# 9. Verify External Editor & Clipboard Selection Replace (Phase 2)
echo
echo "--- Testing External Editor & Clipboard Replace (Phase 2) ---"

# External editor bindings
set -l bind_sp_e_def (bind -M default ' ',e | string trim)
assert_contains "$bind_sp_e_def" "edit_command_buffer" "<space>e in normal mode opens external editor"

set -l bind_sp_e_vis (bind -M visual ' ',e | string trim)
assert_contains "$bind_sp_e_vis" "edit_command_buffer" "<space>e in visual mode opens external editor"

set -l bind_ca_def (bind -M default ctrl-a | string trim)
assert_contains "$bind_ca_def" "__fish_helix_increment 1" "ctrl-a in normal mode increments integer"

set -l bind_cx_def (bind -M default ctrl-x | string trim)
assert_contains "$bind_cx_def" "__fish_helix_increment -1" "ctrl-x in normal mode decrements integer"

set -l bind_cx_ce_ins (bind -M insert ctrl-x,ctrl-e | string trim)
assert_contains "$bind_cx_ce_ins" "edit_command_buffer" "ctrl-x ctrl-e in insert mode opens external editor"

# Clipboard replace bindings
set -l bind_sp_R_def (bind -M default ' ',R | string trim)
assert_contains "$bind_sp_R_def" "__fish_helix_replace_with_clipboard" "<space>R in normal mode replaces with clipboard"

set -l bind_sp_R_vis (bind -M visual ' ',R | string trim)
assert_contains "$bind_sp_R_vis" "__fish_helix_replace_with_clipboard" "<space>R in visual mode replaces with clipboard"

# Interactive execution test: Replace with clipboard on selection
set -l test_clip_sel (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'git checkout feature_branch'
    function commandline
        if contains -- --selection-start \$argv
            echo 13
            return 0
        else if contains -- --selection-end \$argv
            echo 27
            return 0
        else
            builtin commandline \$argv
        end
    end
    function fish_clipboard_paste; echo -n 'main'; end
    __fish_helix_replace_with_clipboard
    builtin commandline -b
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_clip_sel" "git checkout main" "Clipboard replace replaces active selection"

# Interactive execution test: Replace with clipboard on char under cursor (no selection)
set -l test_clip_char (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    function fish_clipboard_paste; echo -n 'X'; end
    commandline -r -- 'abc'
    commandline -C 1
    __fish_helix_replace_with_clipboard
    commandline -b
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_clip_char" "aXc" "Clipboard replace replaces char under cursor when no selection"

# 10. Verify Selection Accuracy (Textobjects mi/ma & Word motions w/W/b/B)
echo
echo "--- Testing Selection Accuracy (Textobjects & Word Motions) ---"

set -l test_buf "git commit -m \"test\""
set -l w_end_0 (__fish_helix_find_next_word_end "w" "$test_buf" 0)
assert_equal "$w_end_0" "3" "find_next_word_end w from 0 stops on trailing space before commit"

set -l w_end_4 (__fish_helix_find_next_word_end "w" "$test_buf" 4)
assert_equal "$w_end_4" "10" "find_next_word_end w from 4 stops on trailing space before -m"

set -l w_end_11 (__fish_helix_find_next_word_end "w" "$test_buf" 11)
assert_equal "$w_end_11" "11" "find_next_word_end w from 11 stops on - (hyphen is its own punctuation word)"

set -l w_end_12 (__fish_helix_find_next_word_end "w" "$test_buf" 12)
assert_equal "$w_end_12" "13" "find_next_word_end w from 12 selects m and trailing space"

set -l W_end_11 (__fish_helix_find_next_word_end "W" "$test_buf" 11)
assert_equal "$W_end_11" "13" "find_next_word_end W from 11 considers hyphen part of BIGWORD -m and trailing space"

set -l b_start_3 (__fish_helix_find_prev_word_start "w" "$test_buf" 3)
assert_equal "$b_start_3" "0" "find_prev_word_start w from space 3 lands on git start"

set -l b_start_10 (__fish_helix_find_prev_word_start "w" "$test_buf" 10)
assert_equal "$b_start_10" "4" "find_prev_word_start w from space 10 lands on commit start"

set -l b_start_7 (__fish_helix_find_prev_word_start "w" "$test_buf" 7)
assert_equal "$b_start_7" "4" "find_prev_word_start w from within commit lands on commit start"

# Underscore and equals tests: FOO_BAR=baz
set -l env_buf "FOO_BAR=baz"
set -l env_w_0 (__fish_helix_find_next_word_end "w" "$env_buf" 0)
assert_equal "$env_w_0" "6" "find_next_word_end w considers underscore part of word FOO_BAR"

set -l env_w_7 (__fish_helix_find_next_word_end "w" "$env_buf" 7)
assert_equal "$env_w_7" "7" "find_next_word_end w considers = its own word"

set -l env_w_8 (__fish_helix_find_next_word_end "w" "$env_buf" 8)
assert_equal "$env_w_8" "10" "find_next_word_end w selects baz"

set -l env_W_0 (__fish_helix_find_next_word_end "W" "$env_buf" 0)
assert_equal "$env_W_0" "10" "find_next_word_end W considers = part of BIGWORD FOO_BAR=baz"

# __fish_helix_step_word_end tests (Helix e/E stepping)
set -l step_e_0 (__fish_helix_step_word_end "e" "foo bar baz" 0)
assert_equal "$step_e_0[1]:$step_e_0[2]" "0:2" "step_word_end e from start of foo selects 0..2"

set -l step_e_2 (__fish_helix_step_word_end "e" "foo bar baz" 2)
assert_equal "$step_e_2[1]:$step_e_2[2]" "3:6" "step_word_end e from end of foo skips space and selects 3..6"

set -l step_e_6 (__fish_helix_step_word_end "e" "foo bar baz" 6)
assert_equal "$step_e_6[1]:$step_e_6[2]" "7:10" "step_word_end e from end of bar skips space and selects 7..10"

set -l step_e_dot (__fish_helix_step_word_end "e" "foo.bar" 2)
assert_equal "$step_e_dot[1]:$step_e_dot[2]" "3:3" "step_word_end e from end of foo before punct selects 3..3"

set -l step_E_dot (__fish_helix_step_word_end "E" "foo.bar baz" 2)
assert_equal "$step_E_dot[1]:$step_E_dot[2]" "2:6" "step_word_end E continues across punct to end of BIGWORD 2..6"

set -l step_e_ws (__fish_helix_step_word_end "e" "foo   " 2)
assert_equal "$step_e_ws[1]:$step_e_ws[2]" "3:5" "step_word_end e on trailing spaces selects trailing spaces 3..5"

set -l step_e_env (__fish_helix_step_word_end "e" "FOO_BAR=baz" 0)
assert_equal "$step_e_env[1]:$step_e_env[2]" "0:6" "step_word_end e treats underscore as word char 0..6"

# Verify normal mode w does not switch to visual mode
set -l test_w_mode (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'git commit -m'
    commandline -C 0
    __fish_helix_normal_w
    echo \$fish_bind_mode
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_w_mode" "default" "Normal mode w keeps mode as default ([NOR]), not visual ([SEL])"

# Interactive textobject selection: mi" and ma" on 'ls -ltra "test"' via PTY
if command -q python3
    set -l pty_quote_to_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")
init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings default
function fish_prompt; echo -n "Q> "; end
function fish_greeting; end
for m in insert default visual
    bind -M $m ctrl-g '\''printf "\\nQSEL=[%s]\\n" (commandline -s | string collect)'\''
end
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.06):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"Q> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit(1)

for data, pause in [
    (b"ils -ltra \"test\"", 0.06), (b"\x1b", 0.08),
    (b"gh11l", 0.06), (b"mi\"", 0.10), (b"\x07", 0.08),
    (b"ma\"", 0.10), (b"\x07", 0.08),
    (b"\x03", 0.06), (b"iexit\n", 0.12),
]:
    send(data, pause)

drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l qsel_states (string match -r -a 'QSEL=\[[^\]]*\]' -- "$pty_quote_to_out")
    if test (count $qsel_states) -ge 2
        set -l test_mi_sel (string match -r 'QSEL=\[([^\]]*)\]' -- "$qsel_states[1]")[2]
        set -l test_ma_sel (string match -r 'QSEL=\[([^\]]*)\]' -- "$qsel_states[2]")[2]
        assert_equal "$test_mi_sel" "test" "mi\" selects strictly inside quotes without closing delimiter"
        assert_equal "$test_ma_sel" '"test"' "ma\" selects around quotes including delimiters but no trailing char"
    else
        assert_equal (count $qsel_states) "2" "PTY mi\"/ma\" quote textobjects: Captured both checkpoints"
    end
else
    echo "  SKIP: python3 not available for mi\"/ma\" quote textobject PTY tests"
end

# Interactive textobject selection: mi" on empty quotes '""'
set -l test_empty_mode (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'ls \"\"'
    commandline -C 4
    __fish_helix_textobject i '\"'
    echo \$fish_bind_mode
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_empty_mode" "default" "mi\" on empty quotes stays in default mode without invalid selection"

# Interactive word motion: w on 'git commit -m' from 4 ('c')
set -l test_w_raw (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'git commit -m'
    commandline -C 4
    set -g recorded_C
    set -g recorded_diff 0
    function commandline
        if test (count \$argv) -ge 2; and test \"\$argv[1]\" = \"-C\"
            set -g recorded_C \$argv[2]
            builtin commandline \$argv
        else if contains -- -f \$argv
            for f in \$argv[2..-1]
                if test \"\$f\" = \"forward-char\"
                    set -g recorded_diff (math \$recorded_diff + 1)
                end
            end
            builtin commandline \$argv
        else
            builtin commandline \$argv
        end
    end
    __fish_helix_normal_w
    set -l sel_end (math \$recorded_C + \$recorded_diff)
    echo \"RESULT:\"(string sub -s (math \$recorded_C + 1) -l (math \$sel_end - \$recorded_C + 1) -- (builtin commandline -b))
" 2>&1)
set -l test_w_match (string match -r '^RESULT:(.*)' -- $test_w_raw)
set -l test_w_sel "$test_w_match[2]"
assert_equal "$test_w_sel" "commit " "w selects word and trailing space without capturing next word"

# Interactive word motion: b on 'git commit -m' from 4 ('c' at word start)
set -l test_b_raw (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'git commit -m'
    commandline -C 4
    set -g recorded_C
    set -g recorded_diff 0
    function commandline
        if test (count \$argv) -ge 2; and test \"\$argv[1]\" = \"-C\"
            set -g recorded_C \$argv[2]
            builtin commandline \$argv
        else if contains -- -f \$argv
            for f in \$argv[2..-1]
                if test \"\$f\" = \"backward-char\"
                    set -g recorded_diff (math \$recorded_diff + 1)
                end
            end
            builtin commandline \$argv
        else
            builtin commandline \$argv
        end
    end
    __fish_helix_normal_b
    set -l sel_start (math \$recorded_C - \$recorded_diff)
    echo \"RESULT:\"(string sub -s (math \$sel_start + 1) -l (math \$recorded_C - \$sel_start + 1) -- (builtin commandline -b))
" 2>&1)
set -l test_b_match (string match -r '^RESULT:(.*)' -- $test_b_raw)
set -l test_b_start_sel "$test_b_match[2]"
assert_equal "$test_b_start_sel" "git " "b from word start excludes current word first character"

# Interactive word motion: b on 'git commit -m' from 7 ('m' within word)
set -l test_b_mid_raw (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'git commit -m'
    commandline -C 7
    set -g recorded_C
    set -g recorded_diff 0
    function commandline
        if test (count \$argv) -ge 2; and test \"\$argv[1]\" = \"-C\"
            set -g recorded_C \$argv[2]
            builtin commandline \$argv
        else if contains -- -f \$argv
            for f in \$argv[2..-1]
                if test \"\$f\" = \"backward-char\"
                    set -g recorded_diff (math \$recorded_diff + 1)
                end
            end
            builtin commandline \$argv
        else
            builtin commandline \$argv
        end
    end
    __fish_helix_normal_b
    set -l sel_start (math \$recorded_C - \$recorded_diff)
    echo \"RESULT:\"(string sub -s (math \$sel_start + 1) -l (math \$recorded_C - \$sel_start + 1) -- (builtin commandline -b))
" 2>&1)
set -l test_b_mid_match (string match -r '^RESULT:(.*)' -- $test_b_mid_raw)
set -l test_b_mid_sel "$test_b_mid_match[2]"
assert_equal "$test_b_mid_sel" "comm" "b from within word selects back to current word start"

# Interactive consecutive normal mode w on 'ls -ltra "test"'
set -l test_consec_w_raw (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'ls -ltra \"test\"'
    commandline -C 0

    set -g cur_pos 0
    set -g sel_start -1
    set -g sel_end -1
    set -g in_sel 0

    function commandline
        if test (count \$argv) -ge 2; and test \"\$argv[1]\" = \"-C\"
            set -g cur_pos \$argv[2]
            if test \$in_sel -eq 0
                set -g sel_start \$cur_pos
                set -g sel_end \$cur_pos
            end
        else if contains -- -f \$argv
            for f in \$argv[2..-1]
                if test \"\$f\" = \"begin-selection\"
                    set -g in_sel 1
                    set -g sel_start \$cur_pos
                    set -g sel_end \$cur_pos
                else if test \"\$f\" = \"end-selection\"
                    set -g in_sel 0
                    set -g sel_start -1
                    set -g sel_end -1
                else if test \"\$f\" = \"forward-char\"
                    set -g cur_pos (math \$cur_pos + 1)
                    if test \$in_sel -eq 1
                        set -g sel_end \$cur_pos
                    end
                end
            end
        else if contains -- -C \$argv
            echo \$cur_pos
        else if contains -- -b \$argv
            echo 'ls -ltra \"test\"'
        else if contains -- -s \$argv
            if test \$in_sel -eq 1
                set -l min_p (math \"min(\$sel_start, \$cur_pos)\")
                set -l max_p (math \"max(\$sel_start, \$cur_pos)\")
                string sub -s (math \$min_p + 1) -l (math \$max_p - \$min_p + 1) -- 'ls -ltra \"test\"'
            end
        else if contains -- --selection-start \$argv
            if test \$in_sel -eq 1
                math \"min(\$sel_start, \$cur_pos)\"
                return 0
            end
            return 1
        else if contains -- --selection-end \$argv
            if test \$in_sel -eq 1
                math \"max(\$sel_start, \$cur_pos) + 1\"
                return 0
            end
            return 1
        end
    end

    __fish_helix_normal_w
    set -l sel1 (commandline -s)
    set -l mode1 \$fish_bind_mode

    __fish_helix_normal_w
    set -l sel2 (commandline -s)
    set -l mode2 \$fish_bind_mode

    __fish_helix_normal_w
    set -l sel3 (commandline -s)
    set -l mode3 \$fish_bind_mode

    __fish_helix_normal_w
    set -l sel4 (commandline -s)

    __fish_helix_normal_w
    set -l sel5 (commandline -s)

    __fish_helix_normal_w
    set -l sel6 (commandline -s)

    echo \"P1:\$sel1|M1:\$mode1|P2:\$sel2|M2:\$mode2|P3:\$sel3|M3:\$mode3|P4:\$sel4|P5:\$sel5|P6:\$sel6\"
" 2>&1)
set -l match_consec (string match -r 'P1:(.*)\|M1:(.*)\|P2:(.*)\|M2:(.*)\|P3:(.*)\|M3:(.*)\|P4:(.*)\|P5:(.*)\|P6:(.*)' -- $test_consec_w_raw)
assert_equal "$match_consec[2]" "ls " "Consecutive w press 1 selects 'ls '"
assert_equal "$match_consec[3]" "default" "Consecutive w press 1 keeps default mode"
assert_equal "$match_consec[4]" "-" "Consecutive w press 2 selects '-' as its own word"
assert_equal "$match_consec[5]" "default" "Consecutive w press 2 keeps default mode"
assert_equal "$match_consec[6]" "ltra " "Consecutive w press 3 selects 'ltra '"
assert_equal "$match_consec[7]" "default" "Consecutive w press 3 keeps default mode"
assert_equal "$match_consec[8]" '"' "Consecutive w press 4 selects '\"' as its own word"
assert_equal "$match_consec[9]" "test" "Consecutive w press 5 selects 'test'"
assert_equal "$match_consec[10]" '"' "Consecutive w press 6 selects '\"'"

# Interactive consecutive normal mode w on 'git commit -m "test"'
set -l test_consec_w_git_raw (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'git commit -m \"test\"'
    commandline -C 0

    set -g cur_pos 0
    set -g sel_start -1
    set -g sel_end -1
    set -g in_sel 0

    function commandline
        if test (count \$argv) -ge 2; and test \"\$argv[1]\" = \"-C\"
            set -g cur_pos \$argv[2]
            if test \$in_sel -eq 0
                set -g sel_start \$cur_pos
                set -g sel_end \$cur_pos
            end
        else if contains -- -f \$argv
            for f in \$argv[2..-1]
                if test \"\$f\" = \"begin-selection\"
                    set -g in_sel 1
                    set -g sel_start \$cur_pos
                    set -g sel_end \$cur_pos
                else if test \"\$f\" = \"end-selection\"
                    set -g in_sel 0
                    set -g sel_start -1
                    set -g sel_end -1
                else if test \"\$f\" = \"forward-char\"
                    set -g cur_pos (math \$cur_pos + 1)
                    if test \$in_sel -eq 1
                        set -g sel_end \$cur_pos
                    end
                end
            end
        else if contains -- -C \$argv
            echo \$cur_pos
        else if contains -- -b \$argv
            echo 'git commit -m \"test\"'
        else if contains -- -s \$argv
            if test \$in_sel -eq 1
                set -l min_p (math \"min(\$sel_start, \$cur_pos)\")
                set -l max_p (math \"max(\$sel_start, \$cur_pos)\")
                string sub -s (math \$min_p + 1) -l (math \$max_p - \$min_p + 1) -- 'git commit -m \"test\"'
            end
        else if contains -- --selection-start \$argv
            if test \$in_sel -eq 1
                math \"min(\$sel_start, \$cur_pos)\"
                return 0
            end
            return 1
        else if contains -- --selection-end \$argv
            if test \$in_sel -eq 1
                math \"max(\$sel_start, \$cur_pos) + 1\"
                return 0
            end
            return 1
        end
    end

    __fish_helix_normal_w
    set -l sel1 (commandline -s)

    __fish_helix_normal_w
    set -l sel2 (commandline -s)

    __fish_helix_normal_w
    set -l sel3 (commandline -s)

    __fish_helix_normal_w
    set -l sel4 (commandline -s)

    __fish_helix_normal_w
    set -l sel5 (commandline -s)

    __fish_helix_normal_w
    set -l sel6 (commandline -s)

    __fish_helix_normal_w
    set -l sel7 (commandline -s)

    echo \"P1:\$sel1|P2:\$sel2|P3:\$sel3|P4:\$sel4|P5:\$sel5|P6:\$sel6|P7:\$sel7\"
" 2>&1)
set -l match_consec_git (string match -r 'P1:(.*)\|P2:(.*)\|P3:(.*)\|P4:(.*)\|P5:(.*)\|P6:(.*)\|P7:(.*)' -- $test_consec_w_git_raw)
assert_equal "$match_consec_git[2]" "git " "git consecutive w press 1 selects 'git '"
assert_equal "$match_consec_git[3]" "commit " "git consecutive w press 2 selects 'commit '"
assert_equal "$match_consec_git[4]" "-" "git consecutive w press 3 selects '-' as its own word"
assert_equal "$match_consec_git[5]" "m " "git consecutive w press 4 selects 'm '"
assert_equal "$match_consec_git[6]" '"' "git consecutive w press 5 selects '\"'"
assert_equal "$match_consec_git[7]" "test" "git consecutive w press 6 selects 'test'"
assert_equal "$match_consec_git[8]" '"' "git consecutive w press 7 selects closing '\"'"

# Interactive consecutive normal mode W (BIGWORD) on 'ls -ltra "test"'
set -l test_consec_W_raw (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'ls -ltra \"test\"'
    commandline -C 0

    set -g cur_pos 0
    set -g sel_start -1
    set -g sel_end -1
    set -g in_sel 0

    function commandline
        if test (count \$argv) -ge 2; and test \"\$argv[1]\" = \"-C\"
            set -g cur_pos \$argv[2]
            if test \$in_sel -eq 0
                set -g sel_start \$cur_pos
                set -g sel_end \$cur_pos
            end
        else if contains -- -f \$argv
            for f in \$argv[2..-1]
                if test \"\$f\" = \"begin-selection\"
                    set -g in_sel 1
                    set -g sel_start \$cur_pos
                    set -g sel_end \$cur_pos
                else if test \"\$f\" = \"end-selection\"
                    set -g in_sel 0
                    set -g sel_start -1
                    set -g sel_end -1
                else if test \"\$f\" = \"forward-char\"
                    set -g cur_pos (math \$cur_pos + 1)
                    if test \$in_sel -eq 1
                        set -g sel_end \$cur_pos
                    end
                end
            end
        else if contains -- -C \$argv
            echo \$cur_pos
        else if contains -- -b \$argv
            echo 'ls -ltra \"test\"'
        else if contains -- -s \$argv
            if test \$in_sel -eq 1
                set -l min_p (math \"min(\$sel_start, \$cur_pos)\")
                set -l max_p (math \"max(\$sel_start, \$cur_pos)\")
                string sub -s (math \$min_p + 1) -l (math \$max_p - \$min_p + 1) -- 'ls -ltra \"test\"'
            end
        else if contains -- --selection-start \$argv
            if test \$in_sel -eq 1
                math \"min(\$sel_start, \$cur_pos)\"
                return 0
            end
            return 1
        else if contains -- --selection-end \$argv
            if test \$in_sel -eq 1
                math \"max(\$sel_start, \$cur_pos) + 1\"
                return 0
            end
            return 1
        end
    end

    __fish_helix_normal_W
    set -l sel1 (commandline -s)

    __fish_helix_normal_W
    set -l sel2 (commandline -s)

    __fish_helix_normal_W
    set -l sel3 (commandline -s)

    echo \"W1:\$sel1|W2:\$sel2|W3:\$sel3\"
" 2>&1)
set -l match_consec_W (string match -r 'W1:(.*)\|W2:(.*)\|W3:(.*)' -- $test_consec_W_raw)
assert_equal "$match_consec_W[2]" "ls " "Consecutive W press 1 selects 'ls '"
assert_equal "$match_consec_W[3]" "-ltra " "Consecutive W press 2 considers hyphen part of BIGWORD '-ltra '"
assert_equal "$match_consec_W[4]" '"test"' "Consecutive W press 3 considers quotes part of BIGWORD '\"test\"'"

# Interactive normal mode w on 'FOO_BAR=baz'
set -l test_env_w_raw (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'FOO_BAR=baz'
    commandline -C 0

    set -g cur_pos 0
    set -g sel_start -1
    set -g sel_end -1
    set -g in_sel 0

    function commandline
        if test (count \$argv) -ge 2; and test \"\$argv[1]\" = \"-C\"
            set -g cur_pos \$argv[2]
            if test \$in_sel -eq 0
                set -g sel_start \$cur_pos
                set -g sel_end \$cur_pos
            end
        else if contains -- -f \$argv
            for f in \$argv[2..-1]
                if test \"\$f\" = \"begin-selection\"
                    set -g in_sel 1
                    set -g sel_start \$cur_pos
                    set -g sel_end \$cur_pos
                else if test \"\$f\" = \"end-selection\"
                    set -g in_sel 0
                    set -g sel_start -1
                    set -g sel_end -1
                else if test \"\$f\" = \"forward-char\"
                    set -g cur_pos (math \$cur_pos + 1)
                    if test \$in_sel -eq 1
                        set -g sel_end \$cur_pos
                    end
                end
            end
        else if contains -- -C \$argv
            echo \$cur_pos
        else if contains -- -b \$argv
            echo 'FOO_BAR=baz'
        else if contains -- -s \$argv
            if test \$in_sel -eq 1
                set -l min_p (math \"min(\$sel_start, \$cur_pos)\")
                set -l max_p (math \"max(\$sel_start, \$cur_pos)\")
                string sub -s (math \$min_p + 1) -l (math \$max_p - \$min_p + 1) -- 'FOO_BAR=baz'
            end
        else if contains -- --selection-start \$argv
            if test \$in_sel -eq 1
                math \"min(\$sel_start, \$cur_pos)\"
                return 0
            end
            return 1
        else if contains -- --selection-end \$argv
            if test \$in_sel -eq 1
                math \"max(\$sel_start, \$cur_pos) + 1\"
                return 0
            end
            return 1
        end
    end

    __fish_helix_normal_w
    set -l sel1 (commandline -s)

    __fish_helix_normal_w
    set -l sel2 (commandline -s)

    __fish_helix_normal_w
    set -l sel3 (commandline -s)

    echo \"E1:\$sel1|E2:\$sel2|E3:\$sel3\"
" 2>&1)
set -l match_env_w (string match -r 'E1:(.*)\|E2:(.*)\|E3:(.*)' -- $test_env_w_raw)
assert_equal "$match_env_w[2]" "FOO_BAR" "w considers underscore part of word 'FOO_BAR'"
assert_equal "$match_env_w[3]" "=" "w considers '=' its own word"
assert_equal "$match_env_w[4]" "baz" "w selects 'baz'"

# Interactive visual mode w extends selection
set -l test_vis_w_raw (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'ls -ltra \"test\"'
    commandline -C 0

    set -g cur_pos 0
    set -g sel_start -1
    set -g sel_end -1
    set -g in_sel 0

    function commandline
        if test (count \$argv) -ge 2; and test \"\$argv[1]\" = \"-C\"
            set -g cur_pos \$argv[2]
            if test \$in_sel -eq 0
                set -g sel_start \$cur_pos
                set -g sel_end \$cur_pos
            end
        else if contains -- -f \$argv
            for f in \$argv[2..-1]
                if test \"\$f\" = \"begin-selection\"
                    set -g in_sel 1
                    set -g sel_start \$cur_pos
                    set -g sel_end \$cur_pos
                else if test \"\$f\" = \"end-selection\"
                    set -g in_sel 0
                    set -g sel_start -1
                    set -g sel_end -1
                else if test \"\$f\" = \"forward-char\"
                    set -g cur_pos (math \$cur_pos + 1)
                    if test \$in_sel -eq 1
                        set -g sel_end \$cur_pos
                    end
                end
            end
        else if contains -- -C \$argv
            echo \$cur_pos
        else if contains -- -b \$argv
            echo 'ls -ltra \"test\"'
        end
    end

    set fish_bind_mode visual
    commandline -f begin-selection
    __fish_helix_visual_w
    set -l sel1 (string sub -s (math \$sel_start + 1) -l (math \$sel_end - \$sel_start + 1) -- 'ls -ltra \"test\"')
    set -l mode1 \$fish_bind_mode

    __fish_helix_visual_w
    set -l sel2 (string sub -s (math \$sel_start + 1) -l (math \$sel_end - \$sel_start + 1) -- 'ls -ltra \"test\"')
    set -l mode2 \$fish_bind_mode

    __fish_helix_visual_w
    set -l sel3 (string sub -s (math \$sel_start + 1) -l (math \$sel_end - \$sel_start + 1) -- 'ls -ltra \"test\"')

    echo \"V1:\$sel1|M1:\$mode1|V2:\$sel2|M2:\$mode2|V3:\$sel3\"
" 2>&1)
set -l match_vis (string match -r 'V1:(.*)\|M1:(.*)\|V2:(.*)\|M2:(.*)\|V3:(.*)' -- $test_vis_w_raw)
assert_equal "$match_vis[2]" "ls " "Visual mode w press 1 selects 'ls '"
assert_equal "$match_vis[3]" "visual" "Visual mode w press 1 maintains visual mode"
assert_equal "$match_vis[4]" "ls -" "Visual mode w press 2 extends selection across hyphen 'ls -'"
assert_equal "$match_vis[5]" "visual" "Visual mode w press 2 maintains visual mode"
assert_equal "$match_vis[6]" "ls -ltra " "Visual mode w press 3 extends selection across 'ls -ltra '"

# ==============================================================================
# Phase 3 Tests: Selection Manipulation (_, J, Alt+J, Alt+:, r)
# ==============================================================================
echo "--- Testing Phase 3: Selection Manipulation & Replace ---"

# 1. Keybindings check
set -l bind_trim_def (bind -M default _ | string trim)
assert_contains "$bind_trim_def" "__fish_helix_trim_selection" "_ in default mode trims selection"

set -l bind_trim_vis (bind -M visual _ | string trim)
assert_contains "$bind_trim_vis" "__fish_helix_trim_selection" "_ in visual mode trims selection"

set -l bind_join_def (bind -M default J | string trim)
assert_contains "$bind_join_def" "__fish_helix_join_lines with_space" "J in default mode joins lines with space"

set -l bind_join_nosp_def (bind -M default \eJ | string trim)
assert_contains "$bind_join_nosp_def" "__fish_helix_join_lines no_space" "Alt+J in default mode joins lines without space"

set -l bind_join_vis (bind -M visual J | string trim)
assert_contains "$bind_join_vis" "__fish_helix_join_lines with_space" "J in visual mode joins lines with space"

set -l bind_join_nosp_vis (bind -M visual \eJ | string trim)
assert_contains "$bind_join_nosp_vis" "__fish_helix_join_lines no_space" "Alt+J in visual mode joins lines without space"

set -l bind_fwd_def (bind -M default \e: | string trim)
assert_contains "$bind_fwd_def" "__fish_helix_ensure_forward_selection" "Alt+: in default mode ensures forward selection"

set -l bind_fwd_vis (bind -M visual \e: | string trim)
assert_contains "$bind_fwd_vis" "__fish_helix_ensure_forward_selection" "Alt+: in visual mode ensures forward selection"

set -l bind_rep_def (bind -M default r | string trim)
assert_contains "$bind_rep_def" "__fish_helix_prepare_replace" "r in default mode prepares character replace"

set -l bind_rep_vis (bind -M visual r | string trim)
assert_contains "$bind_rep_vis" "__fish_helix_prepare_replace" "r in visual mode prepares character replace"

set -l bind_rep_mode_wild (bind -M replace_one '' | string trim)
assert_contains "$bind_rep_mode_wild" "get-key" "replace_one wildcard uses get-key"
assert_contains "$bind_rep_mode_wild" "__fish_helix_execute_replace" "replace_one wildcard executes replace"

set -l bind_rep_compat_wild (bind -M helix_replace_one '' | string trim)
assert_contains "$bind_rep_compat_wild" "get-key" "helix_replace_one wildcard uses get-key"
assert_contains "$bind_rep_compat_wild" "__fish_helix_execute_replace" "helix_replace_one wildcard executes replace"

set -l test_prep_mode (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'cat'
    commandline -C 1
    __fish_helix_prepare_replace
    echo \$fish_bind_mode
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_prep_mode" "replace_one" "__fish_helix_prepare_replace sets fish_bind_mode to replace_one"

# 2. Interactive execution: _ (Trim selection)
set -l test_trim_raw (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'ls -ltra'
    commandline -C 0

    set -g cur_pos 2
    set -g sel_start 0
    set -g in_sel 1

    function commandline
        if test (count \$argv) -ge 2; and test \"\$argv[1]\" = \"-C\"
            set -g cur_pos \$argv[2]
            if test \$in_sel -eq 0
                set -g sel_start \$cur_pos
            end
        else if contains -- -f \$argv
            for f in \$argv[2..-1]
                if test \"\$f\" = \"begin-selection\"
                    set -g in_sel 1
                    set -g sel_start \$cur_pos
                else if test \"\$f\" = \"end-selection\"
                    set -g in_sel 0
                    set -g sel_start -1
                else if test \"\$f\" = \"forward-char\"
                    set -g cur_pos (math \$cur_pos + 1)
                end
            end
        else if contains -- -C \$argv
            echo \$cur_pos
        else if contains -- -b \$argv
            echo 'ls -ltra'
        else if contains -- -s \$argv
            if test \$in_sel -eq 1
                set -l min_p (math \"min(\$sel_start, \$cur_pos)\")
                set -l max_p (math \"max(\$sel_start, \$cur_pos)\")
                string sub -s (math \$min_p + 1) -l (math \$max_p - \$min_p + 1) -- 'ls -ltra'
            end
        else if contains -- --selection-start \$argv
            if test \$in_sel -eq 1
                math \"min(\$sel_start, \$cur_pos)\"
                return 0
            end
            return 1
        else if contains -- --selection-end \$argv
            if test \$in_sel -eq 1
                math \"max(\$sel_start, \$cur_pos) + 1\"
                return 0
            end
            return 1
        end
    end

    __fish_helix_trim_selection
    echo (commandline -s)
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_trim_raw" "ls" "_ trims trailing whitespace from selection 'ls '"

# 3. Interactive execution: J (Join lines with space) and Alt+J (without space)
set -l test_join_space (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r (printf '%s\n%s' 'echo hello' '    world')
    commandline -C 0
    __fish_helix_join_lines with_space
    builtin commandline -b
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_join_space" "echo hello world" "J joins multiline command with space"

set -l test_join_nospace (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r (printf '%s\n%s' 'git commit \\\\' '    -m test')
    commandline -C 0
    __fish_helix_join_lines no_space
    builtin commandline -b
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_join_nospace" "git commit \-m test" "Alt+J joins lines without extra space"

# Interactive execution: J on multiline selection
set -l test_join_multisel (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r (printf '%s\n%s\n%s' 'prefix' '  line2' 'suffix')
    function commandline
        if contains -- --selection-start \$argv
            echo 0
            return 0
        else if contains -- --selection-end \$argv
            echo 14
            return 0
        else if contains -- -s \$argv
            printf '%s\n%s\n' 'prefix' '  line2'
            return 0
        else
            builtin commandline \$argv
        end
    end
    __fish_helix_join_lines with_space
    echo (string join ';' -- (builtin commandline -b))
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_join_multisel" "prefix line2;suffix" "J joins multiline active selection with space"

# 4. Interactive execution: Alt+: (Ensure forward selection)
set -l test_fwd_sel (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    set -g swapped 0
    function commandline
        if contains -- --selection-start \$argv
            echo 5
            return 0
        else if contains -- --selection-end \$argv
            echo 10
            return 0
        else if contains -- -C \$argv
            echo 5
            return 0
        else if contains -- -f \$argv; and contains -- swap-selection-start-stop \$argv
            set -g swapped 1
            return 0
        else
            builtin commandline \$argv
        end
    end
    __fish_helix_ensure_forward_selection
    echo \$swapped
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_fwd_sel" "1" "Alt+: swaps selection start/stop when backward"

# 5. Interactive execution: r single char replace and multi-char selection replace
set -l test_rep_single (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'cat'
    commandline -C 1
    __fish_helix_prepare_replace
    __fish_helix_execute_replace 'o'
    builtin commandline -b
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_rep_single" "cot" "r replaces single char under cursor ('cat' -> 'cot')"

set -l test_rep_multi (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'foo bar'
    function commandline
        if contains -- --selection-start \$argv
            echo 0
            return 0
        else if contains -- --selection-end \$argv
            echo 3
            return 0
        else if contains -- -s \$argv
            echo 'foo'
        else
            builtin commandline \$argv
        end
    end
    __fish_helix_prepare_replace
    __fish_helix_execute_replace '-'
    builtin commandline -b
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_rep_multi" "--- bar" "r replaces every character of active selection ('foo' -> '---')"

# 12. Verify Discovery, Navigation & Housekeeping (Phase 4)
echo
echo "--- Testing Discovery & Navigation (Phase 4) ---"

# gm (jump to matching bracket alias) bindings
set -l bind_gm_def (bind -M default g,m | string trim)
assert_contains "$bind_gm_def" "__fish_helix_match_bracket" "gm in default mode jumps to matching bracket"

set -l bind_gm_vis (bind -M visual g,m | string trim)
assert_contains "$bind_gm_vis" "__fish_helix_match_bracket" "gm in visual mode jumps to matching bracket"

# <space>? and <space>h cheatsheet bindings
set -l bind_sp_q_def (bind -M default ' ',? | string trim)
assert_contains "$bind_sp_q_def" "__fish_helix_cheatsheet" "<space>? in default mode opens cheatsheet"

set -l bind_sp_h_def (bind -M default ' ',h | string trim)
assert_contains "$bind_sp_h_def" "__fish_helix_cheatsheet" "<space>h in default mode opens cheatsheet"

set -l bind_sp_q_vis (bind -M visual ' ',? | string trim)
assert_contains "$bind_sp_q_vis" "__fish_helix_cheatsheet" "<space>? in visual mode opens cheatsheet"

set -l bind_sp_h_vis (bind -M visual ' ',h | string trim)
assert_contains "$bind_sp_h_vis" "__fish_helix_cheatsheet" "<space>h in visual mode opens cheatsheet"

# Interactive execution: __fish_helix_cheatsheet output
set -l test_cs_raw (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    __fish_helix_cheatsheet
" 2>&1)
assert_contains "$test_cs_raw" "Helix Keybindings Cheatsheet" "Cheatsheet contains header title"
assert_contains "$test_cs_raw" "MOTIONS / SELECTIONS" "Cheatsheet contains motions section"
assert_contains "$test_cs_raw" "MATCH & SURROUND" "Cheatsheet contains match and surround section"
assert_contains "$test_cs_raw" "EDITING & CLIPBOARD" "Cheatsheet contains editing and clipboard section"


# ==============================================================================
# --- Testing Phase 1: Visual Mode Counts, Alt-x Line Shrinking, & Multiline Indentation ---
# ==============================================================================
echo "--- Testing Phase 1: Visual Mode Counts, Alt-x Line Shrinking, & Multiline Indentation ---"

# Alt-x bindings in default and visual mode
set -l bind_alt_x_def (bind -M default \ex | string trim)
assert_contains "$bind_alt_x_def" "__fish_helix_shrink_to_line_bounds" "Alt-x in default mode binds to shrink_to_line_bounds"

set -l bind_alt_x_vis (bind -M visual \ex | string trim)
assert_contains "$bind_alt_x_vis" "__fish_helix_shrink_to_line_bounds" "Alt-x in visual mode binds to shrink_to_line_bounds"

# Visual mode indentation bindings (> and <)
set -l bind_indent_vis (bind -M visual \> | string trim)
assert_contains "$bind_indent_vis" "__fish_helix_indent" "> in visual mode binds to __fish_helix_indent"

set -l bind_unindent_vis (bind -M visual \< | string trim)
assert_contains "$bind_unindent_vis" "__fish_helix_unindent" "< in visual mode binds to __fish_helix_unindent"

# Visual mode digit count bindings (1-9, 0)
set -l bind_vis_1 (bind -M visual 1 | string trim)
assert_contains "$bind_vis_1" "__fish_helix_arg_digit 1" "1 in visual mode binds to __fish_helix_arg_digit"

set -l bind_vis_9 (bind -M visual 9 | string trim)
assert_contains "$bind_vis_9" "__fish_helix_arg_digit 9" "9 in visual mode binds to __fish_helix_arg_digit"

set -l bind_vis_0 (bind -M visual 0 | string trim)
assert_contains "$bind_vis_0" "__fish_helix_arg_digit 0" "0 in visual mode binds to __fish_helix_arg_digit when count active"

# Visual mode movement bindings
set -l bind_vis_h (bind -M visual h | string trim)
assert_contains "$bind_vis_h" "__fish_helix_visual_h" "h in visual mode binds to __fish_helix_visual_h"

set -l bind_vis_l (bind -M visual l | string trim)
assert_contains "$bind_vis_l" "__fish_helix_visual_l" "l in visual mode binds to __fish_helix_visual_l"

set -l bind_vis_k (bind -M visual k | string trim)
assert_contains "$bind_vis_k" "__fish_helix_visual_k" "k in visual mode binds to __fish_helix_visual_k"

set -l bind_vis_j (bind -M visual j | string trim)
assert_contains "$bind_vis_j" "__fish_helix_visual_j" "j in visual mode binds to __fish_helix_visual_j"

set -l bind_vis_e (bind -M visual e | string trim)
assert_contains "$bind_vis_e" "__fish_helix_visual_e" "e in visual mode binds to __fish_helix_visual_e"

set -l bind_vis_E (bind -M visual E | string trim)
assert_contains "$bind_vis_E" "__fish_helix_visual_E" "E in visual mode binds to __fish_helix_visual_E"

# Functional: Alt-x (shrink_to_line_bounds) on partial multiline selection
set -l test_shrink_multi (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r (printf '%s\n%s\n%s' 'line1' 'line2' 'line3')
    # Mock selection from pos 2 (in line1) to pos 14 (in line3)
    function commandline
        if contains -- --selection-start \$argv
            echo 2
            return 0
        else if contains -- --selection-end \$argv
            echo 14
            return 0
        else if contains -- -s \$argv
            echo 'line2'
            return 0
        end
        builtin commandline \$argv
    end
    __fish_helix_shrink_to_line_bounds
    echo (builtin commandline -C)
" 2>&1 | tail -n 1 | string trim)
# Line 2 starts at index 6 in 'line1\nline2\nline3'
assert_equal "$test_shrink_multi" "6" "Alt-x shrinks partial multiline selection to line 2 start (pos 6)"

# Functional: Alt-x on sub-line selection collapses selection
set -l test_shrink_subline (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r 'hello world'
    function commandline
        if contains -- --selection-start \$argv
            echo 2
            return 0
        else if contains -- --selection-end \$argv
            echo 5
            return 0
        end
        builtin commandline \$argv
    end
    __fish_helix_shrink_to_line_bounds
    echo \$fish_bind_mode
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_shrink_subline" "default" "Alt-x on sub-line selection collapses selection to default mode"

# Functional: Indent multiline selection
set -l test_indent_multi (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r (printf '%s\n%s\n%s' 'echo 1' 'echo 2' 'echo 3')
    function commandline
        if contains -- --selection-start \$argv
            echo 0
            return 0
        else if contains -- --selection-end \$argv
            echo 12
            return 0
        end
        builtin commandline \$argv
    end
    __fish_helix_indent
    builtin commandline -b
" 2>&1 | tail -n 3)
set -l expected_indent_multi (printf '%s\n%s\n%s' '    echo 1' '    echo 2' 'echo 3')
assert_equal "$test_indent_multi" "$expected_indent_multi" "> indents all lines within multiline selection"

# Functional: Indent with repeat count (2>)
set -l test_indent_count (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r 'echo single'
    commandline -C 0
    __fish_helix_arg_digit 2
    __fish_helix_indent
    builtin commandline -b
" 2>&1 | tail -n 1)
assert_equal "$test_indent_count" "        echo single" "2> indents line by 8 spaces"

# Functional: Unindent multiline selection
set -l test_unindent_multi (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r (printf '%s\n%s\n%s' '    line1' '    line2' 'line3')
    function commandline
        if contains -- --selection-start \$argv
            echo 0
            return 0
        else if contains -- --selection-end \$argv
            echo 18
            return 0
        end
        builtin commandline \$argv
    end
    __fish_helix_unindent
    builtin commandline -b
" 2>&1 | tail -n 3)
set -l expected_unindent_multi (printf '%s\n%s\n%s' 'line1' 'line2' 'line3')
assert_equal "$test_unindent_multi" "$expected_unindent_multi" "< unindents all lines within multiline selection"

# Functional: 3x selects 3 lines
set -l test_3x (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r (printf '%s\n%s\n%s' 'alpha' 'beta' 'gamma')
    commandline -C 0
    __fish_helix_arg_digit 3
    __fish_helix_select_line
    echo \$fish_bind_mode
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_3x" "default" "3x keeps default mode while selecting lines"

echo
echo "--- Testing Helix Registers (Phase 2) ---"
# Keybindings verification
set -l bind_reg_def (bind -M default '"' | string trim)
assert_contains "$bind_reg_def" "__fish_helix_select_register" "\" in default mode enters register selection"

set -l bind_reg_vis (bind -M visual '"' | string trim)
assert_contains "$bind_reg_vis" "__fish_helix_select_register" "\" in visual mode enters register selection"

set -l bind_show_reg_def (bind -M default ' "' | string trim)
assert_contains "$bind_show_reg_def" "__fish_helix_show_registers" "<space>\" in default mode shows registers"

set -l bind_show_reg_vis (bind -M visual ' "' | string trim)
assert_contains "$bind_show_reg_vis" "__fish_helix_show_registers" "<space>\" in visual mode shows registers"

set -l bind_reg_wild (bind -M helix_register '' | string trim)
assert_contains "$bind_reg_wild" "get-key" "helix_register wildcard uses get-key"
assert_contains "$bind_reg_wild" "__fish_helix_handle_register_key" "helix_register wildcard dispatches to __fish_helix_handle_register_key"

set -l bind_reg_vis_wild (bind -M helix_register_visual '' | string trim)
assert_contains "$bind_reg_vis_wild" "get-key" "helix_register_visual wildcard uses get-key"
assert_contains "$bind_reg_vis_wild" "__fish_helix_handle_register_key" "helix_register_visual wildcard dispatches to __fish_helix_handle_register_key"

# Helper logic: __fish_helix_select_register transitions to helix_register and preserves count
set -g __fish_helix_count 3
set -g fish_bind_mode default
__fish_helix_select_register
assert_equal "$fish_bind_mode" "helix_register" "__fish_helix_select_register switches to helix_register mode"
assert_equal "$__fish_helix_prev_mode" "default" "__fish_helix_select_register records previous mode"
assert_equal "$__fish_helix_count" "3" "__fish_helix_select_register preserves pending repeat count (for 3\"cp)"

# Selecting a register via __fish_helix_handle_register_key restores previous mode and normalizes case
__fish_helix_handle_register_key A
assert_equal "$fish_bind_mode" "default" "__fish_helix_handle_register_key restores previous mode default"
assert_equal "$__fish_helix_register" "a" "__fish_helix_handle_register_key normalizes uppercase A to a"
set -e __fish_helix_count

# Helper logic: visual mode transitions to helix_register_visual and back
set -g fish_bind_mode visual
__fish_helix_select_register
assert_equal "$fish_bind_mode" "helix_register_visual" "__fish_helix_select_register in visual mode switches to helix_register_visual"
assert_equal "$__fish_helix_prev_mode" "visual" "__fish_helix_select_register records visual mode"

__fish_helix_handle_register_key '+'
assert_equal "$fish_bind_mode" "visual" "__fish_helix_handle_register_key restores previous mode visual"
assert_equal "$__fish_helix_register" "+" "__fish_helix_handle_register_key sets active register to + from visual"

# Invalid register key in __fish_helix_handle_register_key cancels cleanly
set -g fish_bind_mode visual
__fish_helix_select_register
__fish_helix_handle_register_key left
assert_equal "$fish_bind_mode" "visual" "__fish_helix_handle_register_key restores mode on invalid/named key"
set -l has_reg (set -q __fish_helix_register; and echo 1; or echo 0)
assert_equal "$has_reg" "0" "__fish_helix_handle_register_key clears active register on invalid key"

# Setting and getting registers
__fish_helix_set_register "x" "hello register x"
set -l val_x (__fish_helix_get_register "x")
assert_equal "$val_x" "hello register x" "__fish_helix_get_register retrieves text stored by __fish_helix_set_register"

# Functional: Yank to named register
set -l test_yank_reg (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r 'hello world'
    function commandline
        if contains -- --selection-start \$argv
            echo 6
            return 0
        else if contains -- --selection-end \$argv
            echo 11
            return 0
        end
        builtin commandline \$argv
    end
    __fish_helix_set_active_register 'a'
    __fish_helix_yank
    __fish_helix_get_register 'a'
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_yank_reg" "world" "\"ay yanks selection into register a"

# Functional: Direct chord "by yanks selection into register b
set -l test_chord_yank_b (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r 'ls AGENTS.md'
    function commandline
        if contains -- --selection-start \$argv
            echo 0
            return 0
        else if contains -- --selection-end \$argv
            echo 12
            return 0
        end
        builtin commandline \$argv
    end
    __fish_helix_yank 'b'
    __fish_helix_get_register 'b'
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_chord_yank_b" "ls AGENTS.md" "\"by stores full selection in register b"

# Functional: Paste from named register
set -l test_paste_reg (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    __fish_helix_set_register 'b' 'pasted_text'
    commandline -r 'foo '
    commandline -C 4
    __fish_helix_set_active_register 'b'
    __fish_helix_paste_after
    builtin commandline -b
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_paste_reg" "foo pasted_text" "\"bp pastes from register b"

# Functional: Count paste from named register (3\"cp)
set -l test_count_paste_reg (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    __fish_helix_set_register 'c' 'ha'
    commandline -r ''
    commandline -C 0
    __fish_helix_set_active_register 'c'
    set -g __fish_helix_count 3
    __fish_helix_paste_after
    builtin commandline -b
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_count_paste_reg" "hahaha" "3\"cp repeats paste 3 times from register c"

# Functional: Black hole register \"_d does not clobber default register
set -l test_blackhole_reg (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    __fish_helix_set_register '\"' 'saved_yank'
    commandline -r 'delete this'
    commandline -C 0
    __fish_helix_delete '_'
    __fish_helix_get_register '\"'
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_blackhole_reg" "saved_yank" "\"_d deletes without clobbering default register"

# Functional: Replace with register content (R)
set -l test_replace_reg (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    __fish_helix_set_register 'r' 'WORLD'
    commandline -r 'hello there'
    function commandline
        if contains -- --selection-start \$argv
            echo 6
            return 0
        else if contains -- --selection-end \$argv
            echo 11
            return 0
        end
        builtin commandline \$argv
    end
    __fish_helix_replace_with_register 'r'
    builtin commandline -b
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_replace_reg" "hello WORLD" "\"rR replaces selection with register r content"

# Functional Regression: Default yank (y) and named register yank do NOT invoke fish_clipboard_copy
set -l test_no_clipboard_on_default_yank (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    set -g clip_called 0
    function fish_clipboard_copy
        set -g clip_called (math \$clip_called + 1)
    end
    __fish_helix_set_register '\"' 'default text'
    __fish_helix_set_register 'a' 'named text'
    echo \$clip_called
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_no_clipboard_on_default_yank" "0" "Setting default and named registers does not call fish_clipboard_copy"

set -l test_clipboard_on_plus_yank (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    set -g clip_called 0
    function fish_clipboard_copy
        set -g clip_called (math \$clip_called + 1)
    end
    __fish_helix_set_register '+' 'clipboard text'
    echo \$clip_called
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_clipboard_on_plus_yank" "1" "Setting + register invokes fish_clipboard_copy"

# Functional Regression: Sequential register yanks do not contaminate or lag by one step
set -l test_sequential_register_yanks (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    # Step 1: select register b from default mode and yank
    commandline -r 'ls AGENTS.md'
    commandline -C 0
    __fish_helix_select_register default
    __fish_helix_set_active_register 'b'
    __fish_helix_yank
    set -l reg_b1 (__fish_helix_get_register 'b')

    # Step 2: select register c from default mode and yank AAA
    commandline -r 'AAA'
    commandline -C 0
    __fish_helix_select_register default
    __fish_helix_set_active_register 'c'
    __fish_helix_yank
    set -l reg_b2 (__fish_helix_get_register 'b')
    set -l reg_c2 (__fish_helix_get_register 'c')

    echo \"\$reg_b1:\$reg_b2:\$reg_c2\"
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_sequential_register_yanks" "l:l:A" "Sequential register yanks do not lag or contaminate previous register"

# Functional Regression: Mode restoration when entering from bind modes
set -l test_mode_restore (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    set -g fish_bind_mode helix_register
    __fish_helix_select_register default
    __fish_helix_set_active_register 'b'
    set -l mode_after_default \$fish_bind_mode

    set -g fish_bind_mode helix_register_visual
    __fish_helix_select_register visual
    __fish_helix_set_active_register 'c'
    set -l mode_after_visual \$fish_bind_mode

    echo \"\$mode_after_default:\$mode_after_visual\"
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_mode_restore" "default:visual" "__fish_helix_set_active_register restores default and visual modes correctly without mode lock"

echo
echo "--- Testing Phase 1 Critical Correctness Fixes ---"

# 1. Enter and Ctrl-C bindings in default and visual modes
for k in enter ctrl-j ctrl-m ctrl-enter
    set -l bind_def_exec (bind -M default $k | string trim)
    assert_contains "$bind_def_exec" "execute" "$k in default mode executes commandline"
    assert_contains "$bind_def_exec" "-m insert" "$k in default mode returns to insert mode"

    set -l bind_vis_exec (bind -M visual $k | string trim)
    assert_contains "$bind_vis_exec" "end-selection" "$k in visual mode clears selection"
    assert_contains "$bind_vis_exec" "execute" "$k in visual mode executes commandline"
    assert_contains "$bind_vis_exec" "-m insert" "$k in visual mode returns to insert mode"
end

set -l bind_def_cc (bind -M default ctrl-c | string trim)
assert_contains "$bind_def_cc" "clear-commandline" "ctrl-c in default mode clears commandline"
assert_contains "$bind_def_cc" "end-selection" "ctrl-c in default mode clears selection"

set -l bind_vis_cc (bind -M visual ctrl-c | string trim)
assert_contains "$bind_vis_cc" "clear-commandline" "ctrl-c in visual mode clears commandline"
assert_contains "$bind_vis_cc" "end-selection" "ctrl-c in visual mode clears selection"
assert_contains "$bind_vis_cc" "-m default" "ctrl-c in visual mode returns to default mode"

# 2. fish_helix_cursor preserves pre-set fish_cursor_replace_one (and/or precedence fix)
set -l test_cursor_preset (fish --no-config -c "
    set -g fish_cursor_replace_one block
    set -g fish_cursor_helix_replace_one underscore
    source $plugin_dir/functions/fish_helix_cursor.fish
    fish_helix_cursor
    echo \$fish_cursor_replace_one
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_cursor_preset" "block" "fish_helix_cursor preserves user-configured fish_cursor_replace_one"

set -l test_cursor_inline_preset (fish --no-config -c "
    set -g fish_cursor_replace_one block
    set -g fish_cursor_helix_replace_one underscore
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    fish_helix_cursor
    echo \$fish_cursor_replace_one
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_cursor_inline_preset" "block" "inline fish_helix_cursor preserves user-configured fish_cursor_replace_one"

# 3. __fish_helix_key_bindings_remove_handlers cleans up cursor handlers
set -l test_cleanup_handlers (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    fish_helix_key_bindings
    set -l before (functions -q __fish_helix_cursor_handle; and echo 1; or echo 0)
    set -g __fish_active_key_bindings fish_default_key_bindings
    set -l after_c (functions -q __fish_helix_cursor; and echo 1; or echo 0)
    set -l after_h (functions -q __fish_helix_cursor_handle; and echo 1; or echo 0)
    set -l after_p (functions -q __fish_helix_cursor_handle_preexec; and echo 1; or echo 0)
    printf '\nRESULT:%s:%s:%s:%s\n' \"\$before\" \"\$after_c\" \"\$after_h\" \"\$after_p\"
" 2>&1 | string match -r 'RESULT:[01:]+' | string replace 'RESULT:' '')
assert_equal "$test_cleanup_handlers" "1:0:0:0" "__fish_helix_key_bindings_remove_handlers erases cursor handlers"

# 4. _t68k_fish_helix_uninstall restores original fish_mode_prompt
set -l test_uninstall_restore (fish --no-config -c "
    function fish_mode_prompt; echo -n ORIG_MODE; end
    source $plugin_dir/conf.d/t68k_fish_helix.fish
    _t68k_fish_helix_uninstall
    set -l has_orig (functions -q __fish_helix_original_mode_prompt; and echo 1; or echo 0)
    set -l restored (fish_mode_prompt)
    echo \"\$has_orig:\$restored\"
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_uninstall_restore" "0:ORIG_MODE" "_t68k_fish_helix_uninstall restores original fish_mode_prompt"

set -l test_uninstall_erase (fish --no-config -c "
    functions -e fish_mode_prompt
    source $plugin_dir/conf.d/t68k_fish_helix.fish
    _t68k_fish_helix_uninstall
    functions -q fish_mode_prompt; and echo 1; or echo 0
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_uninstall_erase" "0" "_t68k_fish_helix_uninstall erases fish_mode_prompt if none existed originally"

set -l test_uninstall_vars (fish --no-config -c "
    source $plugin_dir/conf.d/t68k_fish_helix.fish
    set -g __fish_helix_count 3
    set -g __fish_helix_prev_mode default
    set -g __fish_helix_last_jump_kind f
    set -g __fish_helix_reg_default 'hello'
    set -g __fish_helix_reg_a 'world'
    set -g fish_helix_mode_prompt_format '[%s]'
    _t68k_fish_helix_uninstall
    set -l remaining (set -n | string match -r '^(?:__)?fish_helix_.*')
    echo (count \$remaining)
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_uninstall_vars" "0" "_t68k_fish_helix_uninstall erases all global __fish_helix_* and fish_helix_* variables"

set -l tmp_xdg (mktemp -d)
set -l test_uninstall_universal_vars (env XDG_CONFIG_HOME="$tmp_xdg" fish --no-config -c "
    set -U fish_helix_show_mode_prompt true
    set -U fish_helix_atuin false
    source $plugin_dir/conf.d/t68k_fish_helix.fish
    _t68k_fish_helix_uninstall
    set -l remaining (set -n | string match -r '^(?:__)?fish_helix_.*')
    echo (count \$remaining)
" 2>&1 | tail -n 1 | string trim)
rm -rf "$tmp_xdg"
assert_equal "$test_uninstall_universal_vars" "0" "_t68k_fish_helix_uninstall erases universal fish_helix_* variables"

# 5. __fish_helix_show_registers does not interpret escape sequences in register values
set -l test_show_reg_escape (fish --no-config -c "
    source $plugin_dir/functions/__fish_helix_register.fish
    __fish_helix_set_register 'a' 'foo\nbar\tbaz'
    __fish_helix_show_registers
" 2>&1)
assert_contains "$test_show_reg_escape" 'foo\nbar\tbaz' "__fish_helix_show_registers outputs literal backslashes without printf %b interpretation"

# 6. __fish_helix_atuin_search fallback calls commandline -f history-pager repaint-mode
set -l test_atuin_fallback (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    functions -e _atuin_search
    function atuin; return 1; end
    function type; if contains -- atuin \$argv; return 1; end; builtin type \$argv; end
    set -g pager_called 0
    function commandline
        if contains -- -f \$argv; and contains -- history-pager \$argv
            set -g pager_called 1
            return 0
        end
        builtin commandline \$argv
    end
    set -g fish_bind_mode default
    __fish_helix_atuin_search
    echo \"\$pager_called:\$fish_bind_mode\"
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_atuin_fallback" "1:insert" "__fish_helix_atuin_search fallback uses commandline -f history-pager repaint-mode"

# 7. Real interactive Fish PTY regression tests (no commandline mocks)
if type -q python3
    set -l pty_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, re, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")
if not plugin_dir:
    raise SystemExit("PLUGIN_DIR unset")

init_cmd = f"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
function seq
    if test (count $argv) -eq 1 -a "$argv[1]" = "0"
        printf "1\\n0\\n"
    else
        command seq $argv
    end
end
source {plugin_dir}/functions/fish_helix_key_bindings.fish
fish_helix_key_bindings
for m in insert default visual
    bind -M $m \\\\cg '\''printf "\\nSTATE BUF=[%s] SEL=[%s] POS=[%s] MODE=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(string join "\\\\n" -- (commandline -s))" "$(commandline -C)" "$fish_bind_mode"'\''
end
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave,
    stdout=slave,
    stderr=slave,
    preexec_fn=setup_pty,
    close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.15):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.04):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"P> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit("PTY prompt timeout")
buf = b""

# Case 1: Enter in Normal mode
send(b"echo ENTER_NOR_OK")
send(b"\x1b", 0.10)
send(b"\r", 0.20)

# Case 2: Enter in Visual mode
send(b"echo ENTER_VIS_OK")
send(b"\x1b", 0.10)
send(b"v", 0.05)
send(b"\r", 0.20)

# Case 3: Forward selection delete_noyank (w + Alt+d)
send(b"echo first second")
send(b"\x1b", 0.10)
send(b"gh", 0.05)
send(b"w", 0.05)
send(b"w", 0.05)
send(b"\x1bd", 0.10)
send(b"\x07", 0.10) # Ctrl-G -> STATE 1
send(b"\x03", 0.08)

# Case 4: Change selection (w + Alt+c) keeps insert mode cleanly
send(b"i", 0.05)
send(b"echo first second")
send(b"\x1b", 0.10)
send(b"gh", 0.05)
send(b"w", 0.05)
send(b"w", 0.05)
send(b"\x1bc", 0.10)
send(b"new ", 0.05)
send(b"\x07", 0.10) # Ctrl-G -> STATE 2
send(b"\x1b", 0.10)
send(b"\x03", 0.08)

# Case 5: Surround add at EOL without selection (ms")
send(b"i", 0.05)
send(b"echo hello")
send(b"\x1b", 0.10)
send(b"ms\"", 0.10)
send(b"\x07", 0.10) # Ctrl-G -> STATE 3
send(b"\x03", 0.08)

# Case 6: Surround delete on multiline buffer (md")
send(b"i", 0.05)
send(b"echo \"one")
send(b"\x1b\r", 0.08) # Alt+Enter newline
send(b"two\"")
send(b"\x1b", 0.10)
send(b"md\"", 0.10)
send(b"\x07", 0.10) # Ctrl-G -> STATE 4
send(b"\x03", 0.08)

# Case 7: Multiline X on forward selection selects full lines
send(b"i", 0.05)
send(b"line1")
send(b"\x1b\r", 0.08)
send(b"line2")
send(b"\x1b", 0.10)
send(b"gg", 0.05)
send(b"v", 0.05)
send(b"l", 0.05)
send(b"j", 0.05)
send(b"X", 0.10)
send(b"\x07", 0.10) # Ctrl-G -> STATE 5
send(b"\x03", 0.08)

# Case 8: gs on unindented line with BSD seq 0 returning 1\n0 stays at col 0
send(b"i", 0.05)
send(b"echo hi")
send(b"\x1b", 0.10)
send(b"gs", 0.10)
send(b"\x07", 0.10) # Ctrl-G -> STATE 6
send(b"\x03", 0.08)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

text = buf.decode("utf-8", errors="replace").replace("\r\n", "\n")
print(text)
' 2>&1 | string collect)

    assert_contains "$pty_out" "ENTER_NOR_OK" "PTY: Enter executes command from Normal mode"
    assert_contains "$pty_out" "ENTER_VIS_OK" "PTY: Enter executes command from Visual mode"

    set -l pty_states (string match -r -a 'STATE BUF=\[[^\]]*\] SEL=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\]' -- "$pty_out")
    assert_equal (count $pty_states) "6" "PTY: Captured all 6 interactive state checkpoints"
    if test (count $pty_states) -ge 6
        assert_equal "$pty_states[1]" "STATE BUF=[echo second] SEL=[] POS=[5] MODE=[default]" "PTY: w + Alt+d deletes forward selection cleanly"
        assert_equal "$pty_states[2]" "STATE BUF=[echo new second] SEL=[] POS=[9] MODE=[insert]" "PTY: w + Alt+c enters insert mode at replaced word start"
        assert_equal "$pty_states[3]" "STATE BUF=[echo \"hello\"] SEL=[] POS=[5] MODE=[default]" "PTY: ms\" wraps word at EOL atomically"
        assert_equal "$pty_states[4]" 'STATE BUF=[echo one\ntwo] SEL=[] POS=[11] MODE=[default]' "PTY: md\" preserves multiline buffer"
        assert_equal "$pty_states[5]" 'STATE BUF=[line1\nline2] SEL=[line1\nline2] POS=[10] MODE=[visual]' "PTY: Multiline X on forward selection selects both lines"
        assert_equal "$pty_states[6]" "STATE BUF=[echo hi] SEL=[] POS=[0] MODE=[default]" "PTY: gs on unindented line stays at col 0 even with BSD seq 0"
    end
else
    echo "  SKIP: python3 not available for interactive PTY tests"
end

# ==============================================================================
# --- Testing Phase 2: Helix Semantics Alignment ---
# ==============================================================================
echo
echo "--- Testing Phase 2: Helix Semantics Alignment ---"

# 1. Binding & helper checks
set -l bind_v_def (bind -M default v | string trim)
assert_contains "$bind_v_def" "commandline --selection-start" "v in default mode preserves existing selection"

set -l bind_f_def (bind -M default f | string trim)
assert_contains "$bind_f_def" "__fish_helix_prepare_jump f" "f in default mode prepares forward jump"

set -l bind_t_def (bind -M default t | string trim)
assert_contains "$bind_t_def" "__fish_helix_prepare_jump t" "t in default mode prepares forward jump-till"

set -l bind_F_def (bind -M default F | string trim)
assert_contains "$bind_F_def" "__fish_helix_prepare_jump F" "F in default mode prepares backward jump"

set -l bind_T_def (bind -M default T | string trim)
assert_contains "$bind_T_def" "__fish_helix_prepare_jump T" "T in default mode prepares backward jump-till"

set -l bind_f_enter_def (bind -M helix_jump enter | string trim)
assert_contains "$bind_f_enter_def" "__fish_helix_execute_jump enter" "f<Enter> via helix_jump selects to EOL without switching to visual"
if string match -q -- "*-m visual*" "$bind_f_def"
    echo "  ✗ FAIL: f in default mode should not force visual mode"
    set failed (math $failed + 1)
else
    echo "  ✓ PASS: f in default mode stays in default mode"
    set passed (math $passed + 1)
end

set -l bind_sp_P_def (bind -M default ' ',P | string trim)
assert_contains "$bind_sp_P_def" "__fish_helix_paste_before '+'" "<space>P in default mode pastes from clipboard before selection/cursor"
set -l bind_sp_p_vis (bind -M visual ' ',p | string trim)
assert_contains "$bind_sp_p_vis" "__fish_helix_paste_after '+'" "<space>p in visual mode pastes from clipboard after selection"
set -l bind_sp_P_vis (bind -M visual ' ',P | string trim)
assert_contains "$bind_sp_P_vis" "__fish_helix_paste_before '+'" "<space>P in visual mode pastes from clipboard before selection"

set -l bind_tilde_def (bind -M default \~ | string trim)
assert_contains "$bind_tilde_def" "__fish_helix_case togglecase-selection" "~ in default mode uses __fish_helix_case"
set -l bind_grave_def (bind -M default \` | string trim)
assert_contains "$bind_grave_def" "__fish_helix_case downcase-selection" "\` in default mode uses __fish_helix_case"
set -l bind_alt_grave_def (bind -M default \e\` | string trim)
assert_contains "$bind_alt_grave_def" "__fish_helix_case upcase-selection" "Alt-\` in default mode uses __fish_helix_case"
set -l bind_tilde_vis (bind -M visual \~ | string trim)
assert_contains "$bind_tilde_vis" "__fish_helix_case togglecase-selection" "~ in visual mode uses __fish_helix_case"

# 2. Unit test: __fish_helix_yank does not mutate buffer
set -l test_yank_nonmutating (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'alpha beta'
    commandline -C 2
    __fish_helix_yank 'a'
    printf '%s:%s\n' (builtin commandline -b) \"\$__fish_helix_reg_a\"
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_yank_nonmutating" "alpha beta:p" "yank into named register captures char without mutating buffer"

# 3. Real interactive Fish PTY tests for Phase 2 (both inline and standalone autoloading)
if type -q python3
    set -l pty2_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

def run_pty_session(init_cmd, steps):
    master, slave = pty.openpty()
    def setup_pty():
        os.setsid()
        fcntl.ioctl(slave, termios.TIOCSCTTY, 0)
    proc = subprocess.Popen(
        ["fish", "--no-config", "-i", "--init-command", init_cmd],
        stdin=slave, stdout=slave, stderr=slave,
        preexec_fn=setup_pty, close_fds=True,
    )
    os.close(slave)
    buf = b""
    def drain(timeout=0.12):
        nonlocal buf
        end = time.time() + timeout
        while time.time() < end:
            r, _, _ = select.select([master], [], [], 0.02)
            if r:
                try:
                    chunk = os.read(master, 4096)
                    if not chunk:
                        break
                    buf += chunk
                except OSError:
                    break
    def wait_for(needle, timeout=8.0):
        end = time.time() + timeout
        while time.time() < end:
            drain(0.04)
            if needle in buf:
                return True
        return False
    def send(data, pause=0.05):
        os.write(master, data)
        time.sleep(pause)
        drain(0.04)

    if not wait_for(b"P> "):
        os.close(master)
        proc.kill()
        proc.wait()
        raise SystemExit("PTY prompt timeout")
    buf = b""

    for data, pause in steps:
        send(data, pause)

    send(b"exit\n", 0.15)
    drain(0.2)
    os.close(master)
    try:
        proc.wait(timeout=2)
    except subprocess.TimeoutExpired:
        proc.kill()
        proc.wait()
    return buf.decode("utf-8", errors="replace").replace("\r\n", "\n")

state_hook = r"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
for m in insert default visual
    bind -M $m \\cg '\''printf "\\nP2 BUF=[%s] SEL=[%s] POS=[%s] MODE=[%s] KR=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(string join "\\\\n" -- (commandline -s))" "$(commandline -C)" "$fish_bind_mode" "$fish_killring[1]"'\''
end
"""

inline_init = f"""
source {plugin_dir}/functions/fish_helix_key_bindings.fish
fish_helix_key_bindings
{state_hook}
"""

steps = [
    # 1: Empty-register p at EOL falls back to Fish killring after Ctrl-W, and subsequent "ay leaves kill-ring intact
    (b"one two", 0.05), (b"\x17", 0.06), (b"three", 0.05), (b"\x1b", 0.08), (b"p", 0.06), (b"\"ay", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 2: f in Normal mode creates selection (fe + d deletes abcde -> fgh)
    (b"i", 0.04), (b"abcdefgh", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"fe", 0.06), (b"d", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: f<Enter> stays in default mode and selects to EOL
    (b"i", 0.04), (b"echo abc", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"f\r", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4: v preserves existing selection (w then v l extends from word selection)
    (b"i", 0.04), (b"alpha beta", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"v", 0.05), (b"l", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 5: p pastes AFTER active selection without replacing (alpha + beta -> alpha betaalpha )
    (b"i", 0.04), (b"alpha beta", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"y", 0.05), (b"w", 0.05), (b"p", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 6: P pastes BEFORE active selection without replacing
    (b"i", 0.04), (b"alpha beta", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"y", 0.05), (b"w", 0.05), (b"P", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 7: R replaces active selection (cursor clamped to 11 in inclusive normal mode)
    (b"i", 0.04), (b"alpha beta", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"y", 0.05), (b"w", 0.05), (b"R", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 8: Non-mutating y: ~ creates undoable edit, then w y u undoes ~ without deleting text
    (b"i", 0.04), (b"alpha", 0.05), (b"\x1b", 0.08), (b"~", 0.06), (b"gh", 0.04), (b"w", 0.05), (b"y", 0.05), (b"u", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 9: ~, `, Alt-` on selection and single char at EOL
    (b"i", 0.04), (b"hello world", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"~", 0.06), (b"gl", 0.04), (b"~", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 10: 1-char word selection fix in normal w ("a b c")
    (b"i", 0.04), (b"a b c", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 11: 1-char word selection fix in visual w ("a b c")
    (b"i", 0.04), (b"a b c", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"v", 0.04), (b"w", 0.05), (b"w", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 12: Count leak prevention: 3 gh w moves 1 word, not 3
    (b"i", 0.04), (b"one two three four", 0.05), (b"\x1b", 0.08), (b"3", 0.04), (b"gh", 0.05), (b"w", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 13: mm on <> and ""
    (b"i", 0.04), (b"echo <ok> \"qt\"", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"f<", 0.05), (b"mm", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"echo <ok> \"qt\"", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"f\"", 0.05), (b"mm", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
]

print("===INLINE===")
print(run_pty_session(inline_init, steps))

# Verify Fisher-style autoloading from functions/ without pre-sourcing standalone files
autoload_init = f"""
set -p fish_function_path {plugin_dir}/functions
fish_helix_key_bindings
{state_hook}
"""
autoload_steps = [
    (b"abcdefgh", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"fe", 0.06), (b"d", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"echo <ok>", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"f<", 0.05), (b"mm", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
]
print("===AUTOLOAD===")
print(run_pty_session(autoload_init, autoload_steps))
' 2>&1 | string collect)

    set -l inline_part (string split "===AUTOLOAD===" -- "$pty2_out")[1]
    set -l autoload_part (string split "===AUTOLOAD===" -- "$pty2_out")[2]

    set -l p2_states (string match -r -a 'P2 BUF=\[[^\]]*\] SEL=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\] KR=\[[^\]]*\]' -- "$inline_part")
    assert_equal (count $p2_states) "14" "PTY Phase 2: Captured all 14 interactive checkpoints"
    if test (count $p2_states) -ge 14
        assert_equal "$p2_states[1]" "P2 BUF=[one threetwo] SEL=[two] POS=[11] MODE=[default] KR=[two]" "PTY: empty-register p falls back to Fish kill-ring and \"ay leaves kill-ring intact"
        assert_equal "$p2_states[2]" "P2 BUF=[fgh] SEL=[] POS=[0] MODE=[default] KR=[abcde]" "PTY: f in Normal mode creates selection deleted by d"
        assert_equal "$p2_states[3]" "P2 BUF=[echo abc] SEL=[echo abc] POS=[7] MODE=[default] KR=[abcde]" "PTY: f<Enter> selects to EOL and stays in default mode"
        assert_equal "$p2_states[4]" "P2 BUF=[alpha beta] SEL=[alpha b] POS=[6] MODE=[visual] KR=[abcde]" "PTY: v preserves existing selection before extending"
        assert_equal "$p2_states[5]" "P2 BUF=[alpha betaalpha ] SEL=[alpha ] POS=[15] MODE=[default] KR=[abcde]" "PTY: p pastes after active selection without replacing it"
        assert_equal "$p2_states[6]" "P2 BUF=[alpha alpha beta] SEL=[alpha ] POS=[11] MODE=[default] KR=[abcde]" "PTY: P pastes before active selection without replacing it"
        assert_equal "$p2_states[7]" "P2 BUF=[alpha alpha ] SEL=[] POS=[11] MODE=[default] KR=[abcde]" "PTY: R replaces active selection with yanked register"
        assert_equal "$p2_states[8]" "P2 BUF=[alpha] SEL=[alpha] POS=[4] MODE=[default] KR=[abcde]" "PTY: non-mutating yank preserves selection and allows u to undo prior edit without deleting text"
        assert_equal "$p2_states[9]" "P2 BUF=[HELLO worlD] SEL=[] POS=[10] MODE=[default] KR=[abcde]" "PTY: ~ toggles case of active selection and EOL single char"
        assert_equal "$p2_states[10]" "P2 BUF=[a b c] SEL=[a ] POS=[1] MODE=[default] KR=[abcde]" "PTY: normal w selects 1-char word and trailing space cleanly"
        assert_equal "$p2_states[11]" "P2 BUF=[a b c] SEL=[a b ] POS=[3] MODE=[visual] KR=[abcde]" "PTY: visual w selects consecutive 1-char words cleanly"
        assert_equal "$p2_states[12]" "P2 BUF=[one two three four] SEL=[one ] POS=[3] MODE=[default] KR=[abcde]" "PTY: count cleared on uncounted gh so subsequent w moves 1 word"
        assert_equal "$p2_states[13]" "P2 BUF=[echo <ok> \"qt\"] SEL=[] POS=[8] MODE=[default] KR=[abcde]" "PTY: mm jumps to matching > bracket"
        assert_equal "$p2_states[14]" "P2 BUF=[echo <ok> \"qt\"] SEL=[] POS=[13] MODE=[default] KR=[abcde]" "PTY: mm jumps to matching quote"
    end

    set -l p2_auto_states (string match -r -a 'P2 BUF=\[[^\]]*\] SEL=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\] KR=\[[^\]]*\]' -- "$autoload_part")
    assert_equal (count $p2_auto_states) "2" "PTY Autoload: Captured both Fisher-style autoload checkpoints"
    if test (count $p2_auto_states) -ge 2
        assert_equal "$p2_auto_states[1]" "P2 BUF=[fgh] SEL=[] POS=[0] MODE=[default] KR=[abcde]" "PTY Autoload: fe d works via fish_function_path"
        assert_equal "$p2_auto_states[2]" "P2 BUF=[echo <ok>] SEL=[] POS=[8] MODE=[default] KR=[abcde]" "PTY Autoload: mm on <> works via fish_function_path"
    end
else
    echo "  SKIP: python3 not available for interactive PTY tests"
end

# ==============================================================================
# --- Testing Phase 3: Deduplication & Fish 4 get-key Modernization ---
# ==============================================================================
echo
echo "--- Testing Phase 3: Deduplication & Fish 4 get-key Modernization ---"

# 1. Single-source-of-truth: zero duplicated helper definitions in fish_helix_key_bindings.fish
set -l kb_funcs (string match -r '^[[:space:]]*function [a-zA-Z0-9_]+' < $plugin_dir/functions/fish_helix_key_bindings.fish | string trim | string replace 'function ' '')
set -l helper_funcs
for hf in $plugin_dir/functions/__fish_helix_*.fish $plugin_dir/functions/fish_helix_cursor.fish
    set -a helper_funcs (string match -r '^[[:space:]]*function [a-zA-Z0-9_]+' < $hf | string trim | string replace 'function ' '')
end
set -l dup_count 0
for fn in $kb_funcs
    if contains -- $fn $helper_funcs
        set dup_count (math $dup_count + 1)
    end
end
assert_equal "$dup_count" "0" "fish_helix_key_bindings.fish contains zero duplicated helper definitions"

# 2. Binding count reduction via wildcard get-key (2,075 -> ~522)
set -l total_binds (count (bind))
if test $total_binds -lt 600
    echo "  ✓ PASS: Total active bindings reduced to $total_binds (< 600, down from 2,075)"
    set passed (math $passed + 1)
else
    echo "  ✗ FAIL: Expected total bindings < 600 after get-key refactor, got $total_binds"
    set failed (math $failed + 1)
end

for minor in replace_one helix_replace_one helix_register helix_register_visual helix_surround_add helix_surround_delete helix_surround_replace_old helix_surround_replace_new helix_textobject_inside helix_textobject_around
    set -l mc (count (bind -M $minor))
    if test $mc -le 10
        echo "  ✓ PASS: Minor mode $minor uses minimal bindings ($mc <= 10)"
        set passed (math $passed + 1)
    else
        echo "  ✗ FAIL: Expected minor mode $minor to have <= 10 bindings, got $mc"
        set failed (math $failed + 1)
    end
end

# 3. Mode prompt reports [MAT] for all new match/surround minor modes
for m in helix_surround_add helix_surround_delete helix_surround_replace_old helix_surround_replace_new helix_textobject_inside helix_textobject_around
    set -l old_mode $fish_bind_mode
    set -g fish_bind_mode $m
    set -l mp (fish_helix_mode_prompt | string replace -r -a '\e(\[[0-9;]*[A-Za-z]|\(B)' '' | string trim)
    assert_equal "$mp" "[MAT]" "fish_helix_mode_prompt displays [MAT] for $m"
    set -g fish_bind_mode $old_mode
end

# 4. Unit tests: __fish_helix_execute_replace safely ignores empty and multi-char $fish_key
set -l test_rep_guard (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- 'cat'
    commandline -C 1
    __fish_helix_prepare_replace
    __fish_helix_execute_replace ''
    set -l after_empty \"\$(builtin commandline -b):\$fish_bind_mode\"
    __fish_helix_prepare_replace
    __fish_helix_execute_replace 'left'
    set -l after_left \"\$(builtin commandline -b):\$fish_bind_mode\"
    echo \"\$after_empty|\$after_left\"
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_rep_guard" "cat:default|cat:default" "__fish_helix_execute_replace aborts cleanly on empty and multi-char named keys"

# 5. Real interactive Fish PTY tests for Fish 4 get-key bindings
if type -q python3
    set -l pty3_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

state_hook = r"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
for m in insert default visual replace_one helix_register helix_register_visual helix_surround_add helix_surround_delete helix_surround_replace_old helix_surround_replace_new helix_textobject_inside helix_textobject_around
    bind -M $m ctrl-g '\''printf "\\nP3 BUF=[%s] SEL=[%s] POS=[%s] MODE=[%s] REG=[%s] OLD=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(string join "\\\\n" -- (commandline -s))" "$(commandline -C)" "$fish_bind_mode" "$__fish_helix_reg_default" "$__fish_helix_surround_old"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.05):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"P> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit("PTY3 prompt timeout")
buf = b""

steps = [
    # 1: r replaces char, quote, backslash, and UTF-8 char (cat -> cot -> c"t -> c"\ -> c"é)
    (b"cat", 0.05), (b"\x1b", 0.08), (b"h", 0.04), (b"ro", 0.06), (b"r\"", 0.06), (b"l", 0.04), (b"r\x5c", 0.06), (b"r", 0.04), ("é".encode("utf-8"), 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 2: r on visual selection (v ll rx: foo bar -> xxx bar)
    (b"i", 0.04), (b"foo bar", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"v", 0.04), (b"ll", 0.04), (b"rx", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: r <Esc>, r <Left>, r <Backspace> abort cleanly without mutating buffer
    (b"i", 0.04), (b"keep", 0.05), (b"\x1b", 0.08), (b"h", 0.04), (b"r\x1b", 0.06), (b"r\x1b[D", 0.06), (b"r\x7f", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4: "by + "bp, then 3"cp and "c3p (count before and after ")
    (b"i", 0.04), (b"ab", 0.05), (b"\x1b", 0.08), (b"h", 0.04), (b"\"by", 0.06), (b"\"bp", 0.06), (b"\"cy", 0.06), (b"3\"cp", 0.06), (b"\"c3p", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 5: v w "ay + gh "aP in visual mode via get-key
    (b"i", 0.04), (b"hello world", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"v", 0.04), (b"w", 0.05), (b"\"ay", 0.06), (b"gh", 0.04), (b"\"aP", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 6: "_d does not clobber default register, and "<Esc> cancels cleanly
    (b"i", 0.04), (b"xyz", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"\"_d", 0.06), (b"\"\x1b", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 7: mi" selects inside quotes via get-key
    (b"i", 0.04), (b"echo \"hi\"", 0.05), (b"\x1b", 0.08), (b"h", 0.04), (b"mi\"", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 8: arbitrary surround delimiter ms* and mr*= via get-key
    (b"i", 0.04), (b"echo word", 0.05), (b"\x1b", 0.08), (b"ms*", 0.06), (b"mr*=", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 9: visual selection surround v ll ms"
    (b"i", 0.04), (b"abcdef", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"v", 0.04), (b"ll", 0.05), (b"ms\"", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 10: mr"<Esc> cancels replace_new cleanly and clears __fish_helix_surround_old
    (b"i", 0.04), (b"echo \"hi\"", 0.05), (b"\x1b", 0.08), (b"mr\"\x1b", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 11: failed v md$ restores visual mode cleanly without getting stuck in MAT
    (b"i", 0.04), (b"plain", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"v", 0.04), (b"l", 0.04), (b"md$", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l p3_states (string match -r -a 'P3 BUF=\[[^\]]*\] SEL=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\] REG=\[[^\]]*\] OLD=\[[^\]]*\]' -- "$pty3_out")
    assert_equal (count $p3_states) "11" "PTY Phase 3: Captured all 11 Fish 4 get-key checkpoints"
    if test (count $p3_states) -ge 11
        assert_equal "$p3_states[1]" 'P3 BUF=[c"é] SEL=[] POS=[2] MODE=[default] REG=[] OLD=[]' "PTY: r<char> supports quotes, backslashes, and UTF-8 via get-key"
        assert_equal "$p3_states[2]" 'P3 BUF=[xxx bar] SEL=[] POS=[0] MODE=[default] REG=[] OLD=[]' "PTY: r replaces visual selection cleanly"
        assert_equal "$p3_states[3]" 'P3 BUF=[keep] SEL=[] POS=[2] MODE=[default] REG=[] OLD=[]' "PTY: r<Esc>, r<Left>, r<Backspace> abort cleanly"
        assert_equal "$p3_states[4]" 'P3 BUF=[aaaaaaaab] SEL=[aaa] POS=[7] MODE=[default] REG=[a] OLD=[]' "PTY: \"by, \"bp, 3\"cp, and \"c3p all work via get-key"
        assert_equal "$p3_states[5]" 'P3 BUF=[hello hello world] SEL=[hello ] POS=[5] MODE=[default] REG=[hello ] OLD=[]' "PTY: v w \"ay and \"aP work in visual/default modes"
        assert_equal "$p3_states[6]" 'P3 BUF=[yz] SEL=[] POS=[0] MODE=[default] REG=[hello ] OLD=[]' "PTY: \"_d preserves default register and \"<Esc> cancels"
        assert_equal "$p3_states[7]" 'P3 BUF=[echo "hi"] SEL=[hi] POS=[7] MODE=[default] REG=[hello ] OLD=[]' "PTY: mi\" selects inside quotes via get-key in default mode"
        assert_equal "$p3_states[8]" 'P3 BUF=[echo =word=] SEL=[] POS=[5] MODE=[default] REG=[hello ] OLD=[]' "PTY: ms* and mr*= work with arbitrary surround delimiters"
        assert_equal "$p3_states[9]" 'P3 BUF=["abc"def] SEL=[] POS=[0] MODE=[default] REG=[hello ] OLD=[]' "PTY: v ll ms\" surrounds visual selection via get-key"
        assert_equal "$p3_states[10]" 'P3 BUF=[echo "hi"] SEL=[] POS=[8] MODE=[default] REG=[hello ] OLD=[]' "PTY: mr\"<Esc> restores default mode and clears __fish_helix_surround_old"
        assert_equal "$p3_states[11]" 'P3 BUF=[plain] SEL=[pl] POS=[1] MODE=[visual] REG=[hello ] OLD=[]' "PTY: failed v md\$ restores visual mode cleanly"
    end
else
    echo "  SKIP: python3 not available for Phase 3 interactive PTY tests"
end

# ==============================================================================
# --- Testing Multiline Register & Clipboard Operations ---
# ==============================================================================
echo
echo "--- Testing Multiline Register & Clipboard Operations ---"

# Unit tests: multiline p, P, R, <space>R, and count repetition
set -l test_ml_paste_after (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    __fish_helix_set_register 'm' (printf 'line1\nline2' | string collect)
    commandline -r -- 'start'
    commandline -C 4
    __fish_helix_paste_after 'm'
    string join '\\n' -- (builtin commandline -b)
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_ml_paste_after" 'startline1\nline2' "__fish_helix_paste_after preserves internal newlines"

set -l test_ml_paste_before (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    __fish_helix_set_register 'm' (printf 'line1\nline2' | string collect)
    commandline -r -- 'end'
    commandline -C 0
    __fish_helix_paste_before 'm'
    string join '\\n' -- (builtin commandline -b)
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_ml_paste_before" 'line1\nline2end' "__fish_helix_paste_before preserves internal newlines"

set -l test_ml_paste_repeat (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    __fish_helix_set_register 'm' (printf 'a\nb' | string collect)
    commandline -r -- ''
    commandline -C 0
    set -g __fish_helix_count 2
    __fish_helix_paste_after 'm'
    string join '\\n' -- (builtin commandline -b)
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_ml_paste_repeat" 'a\nba\nb' "__fish_helix_paste_after preserves newlines across count repetition"

set -l test_ml_replace_reg (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    __fish_helix_set_register 'm' (printf 'top\nbottom' | string collect)
    commandline -r -- 'hello world'
    function commandline
        if contains -- --selection-start \$argv
            echo 6
            return 0
        else if contains -- --selection-end \$argv
            echo 11
            return 0
        end
        builtin commandline \$argv
    end
    __fish_helix_replace_with_register 'm'
    string join '\\n' -- (builtin commandline -b)
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_ml_replace_reg" 'hello top\nbottom' "__fish_helix_replace_with_register preserves internal newlines"

set -l test_ml_replace_clip (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    function fish_clipboard_paste
        printf 'clip1\nclip2'
    end
    commandline -r -- 'hello world'
    function commandline
        if contains -- --selection-start \$argv
            echo 6
            return 0
        else if contains -- --selection-end \$argv
            echo 11
            return 0
        end
        builtin commandline \$argv
    end
    __fish_helix_replace_with_clipboard
    string join '\\n' -- (builtin commandline -b)
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_ml_replace_clip" 'hello clip1\nclip2' "__fish_helix_replace_with_clipboard preserves internal newlines"

set -l test_ml_yank (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    commandline -r -- (printf 'alpha\nbeta')
    function commandline
        if contains -- --selection-start \$argv
            echo 0
            return 0
        else if contains -- --selection-end \$argv
            echo 10
            return 0
        end
        builtin commandline \$argv
    end
    __fish_helix_yank 'm'
    string join '\\n' -- (string split \n -- "\$__fish_helix_reg_m")
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_ml_yank" 'alpha\nbeta' "__fish_helix_yank preserves internal newlines in register"

if type -q python3
    set -l pty_ml_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

state_hook = r"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
function fish_clipboard_paste; printf "clip1\nclip2"; end
for m in insert default visual
    bind -M $m ctrl-g '\''printf "\\nML BUF=[%s] POS=[%s] MODE=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(commandline -C)" "$fish_bind_mode"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.05):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"P> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit("PTY ML prompt timeout")
buf = b""

steps = [
    # 1: % y p on line1\nline2 preserves newline
    (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"%yp", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 2: % y gg P on line1\nline2 preserves newline
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"%yggP", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: % R replaces selection with multiline register from step 2
    (b"i", 0.04), (b"target", 0.05), (b"\x1b", 0.08), (b"%R", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4: % <space>R replaces selection with multiline clipboard
    (b"i", 0.04), (b"target", 0.05), (b"\x1b", 0.08), (b"% R", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 5: P at start of line 2 preserves preceding newline
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"ggyjP", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 6: % d p preserves newline across delete -> paste
    (b"i", 0.04), (b"row1\x1b\rrow2", 0.05), (b"\x1b", 0.08), (b"%dp", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 7: % ms" wraps multiline buffer cleanly
    (b"i", 0.04), (b"aa\x1b\rbb", 0.05), (b"\x1b", 0.08), (b"%ms\"", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l ml_states (string match -r -a 'ML BUF=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\]' -- "$pty_ml_out")
    assert_equal (count $ml_states) "7" "PTY Multiline: Captured all 7 multiline checkpoints"
    if test (count $ml_states) -ge 7
        assert_equal "$ml_states[1]" 'ML BUF=[line1\nline2line1\nline2] POS=[21] MODE=[default]' "PTY: % y p preserves multiline newline"
        assert_equal "$ml_states[2]" 'ML BUF=[line1\nline2line1\nline2] POS=[10] MODE=[default]' "PTY: % y gg P preserves multiline newline"
        assert_equal "$ml_states[3]" 'ML BUF=[line1\nline2] POS=[10] MODE=[default]' "PTY: % R preserves multiline register newline"
        assert_equal "$ml_states[4]" 'ML BUF=[clip1\nclip2] POS=[10] MODE=[default]' "PTY: % <space>R preserves multiline clipboard newline"
        assert_equal "$ml_states[5]" 'ML BUF=[line1\nlline2] POS=[6] MODE=[default]' "PTY: P at start of line 2 preserves preceding newline"
        assert_equal "$ml_states[6]" 'ML BUF=[row1\nrow2] POS=[8] MODE=[default]' "PTY: % d p preserves multiline newline"
        assert_equal "$ml_states[7]" 'ML BUF=["aa\nbb"] POS=[0] MODE=[default]' "PTY: % ms\" preserves multiline newline"
    end
else
    echo "  SKIP: python3 not available for multiline interactive PTY tests"
end

# ==============================================================================
# --- Testing b/B at Buffer Start & x on Sub-Line / Backward Selections ---
# ==============================================================================
echo
echo "--- Testing b/B at Buffer Start & x on Sub-Line Selections ---"

if type -q python3
    set -l pty_bx_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

state_hook = r"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
for m in insert default visual
    bind -M $m ctrl-g '\''printf "\\nBX BUF=[%s] SEL=[%s] POS=[%s] MODE=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(string join "\\\\n" -- (commandline -s))" "$(commandline -C)" "$fish_bind_mode"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.05):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"P> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit("PTY BX prompt timeout")
buf = b""

steps = [
    # 1: gh w b on echo hello selects backward to 0 ([echo ]) matching Helix
    (b"echo hello", 0.05), (b"\x1b", 0.08), (b"ghwb", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 2: gh W B on echo hello selects backward to 0 ([echo ]) matching Helix
    (b"i", 0.04), (b"echo hello", 0.05), (b"\x1b", 0.08), (b"ghWB", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: gh w Alt-; b (backward selection touching 0) keeps selection ([echo ]) at cursor 0
    (b"i", 0.04), (b"echo hello", 0.05), (b"\x1b", 0.08), (b"ghw\x1b;b", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4-5: x on partial word selection expands to full line first, second x extends down
    (b"i", 0.04), (b"line1 word2\x1b\rline2\x1b\rline3", 0.05), (b"\x1b", 0.08), (b"ggwx", 0.06), (b"\x07", 0.08), (b"x", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 6: x on visual partial selection (v l) expands to full line first
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"ggvlx", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 7: x on backward partial selection (gl v h h) expands to full line
    (b"i", 0.04), (b"echo hello", 0.05), (b"\x1b", 0.08), (b"glvhhx", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 8: x on backward full-line selection (gg x Alt-; x) normalizes forward and extends down
    (b"i", 0.04), (b"line1\x1b\rline2\x1b\rline3", 0.05), (b"\x1b", 0.08), (b"ggx\x1b;x", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 9: 2x on partial selection expands to line 1 and extends to line 2
    (b"i", 0.04), (b"line1 word2\x1b\rline2\x1b\rline3", 0.05), (b"\x1b", 0.08), (b"ggw2x", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 10: x on multiline partial selection (gg l v j x) expands both touched lines
    (b"i", 0.04), (b"line1\x1b\rline2\x1b\rline3", 0.05), (b"\x1b", 0.08), (b"gglvjx", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l bx_states (string match -r -a 'BX BUF=\[[^\]]*\] SEL=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\]' -- "$pty_bx_out")
    assert_equal (count $bx_states) "10" "PTY b/B & x: Captured all 10 checkpoints"
    if test (count $bx_states) -ge 10
        assert_equal "$bx_states[1]" 'BX BUF=[echo hello] SEL=[echo ] POS=[0] MODE=[default]' "PTY: gh w b selects backward to 0 ('echo ') matching Helix"
        assert_equal "$bx_states[2]" 'BX BUF=[echo hello] SEL=[echo ] POS=[0] MODE=[default]' "PTY: gh W B selects backward to 0 ('echo ') matching Helix"
        assert_equal "$bx_states[3]" 'BX BUF=[echo hello] SEL=[echo ] POS=[0] MODE=[default]' "PTY: gh w Alt-; b keeps backward selection at 0 matching Helix"
        assert_equal "$bx_states[4]" 'BX BUF=[line1 word2\nline2\nline3] SEL=[line1 word2] POS=[11] MODE=[default]' "PTY: gg w x expands partial selection to full line 1 first"
        assert_equal "$bx_states[5]" 'BX BUF=[line1 word2\nline2\nline3] SEL=[line1 word2\nline2] POS=[17] MODE=[default]' "PTY: second x extends full line selection down to line 2"
        assert_equal "$bx_states[6]" 'BX BUF=[line1\nline2] SEL=[line1] POS=[5] MODE=[visual]' "PTY: gg v l x expands visual sub-line selection to full line 1"
        assert_equal "$bx_states[7]" 'BX BUF=[echo hello] SEL=[echo hello] POS=[9] MODE=[visual]' "PTY: gl v h h x expands backward sub-line selection to full line"
        assert_equal "$bx_states[8]" 'BX BUF=[line1\nline2\nline3] SEL=[line1\nline2] POS=[11] MODE=[default]' "PTY: gg x Alt-; x normalizes backward full-line selection and extends down"
        assert_equal "$bx_states[9]" 'BX BUF=[line1 word2\nline2\nline3] SEL=[line1 word2\nline2] POS=[17] MODE=[default]' "PTY: gg w 2x expands partial line 1 and extends to line 2"
        assert_equal "$bx_states[10]" 'BX BUF=[line1\nline2\nline3] SEL=[line1\nline2] POS=[11] MODE=[visual]' "PTY: gg l v j x expands multiline partial selection to full line bounds"
    end
else
    echo "  SKIP: python3 not available for b/B & x interactive PTY tests"
end

# ==============================================================================
# --- Testing Normal-Mode Selection Collapse on Goto & Arrow/Home/End Keys ---
# ==============================================================================
echo
echo "--- Testing Normal-Mode Selection Collapse on Goto & Arrow/Home/End Keys ---"

for seq in g,h g,l g,g g,e g,t g,b left right home end
    set -l bind_def (bind -M default $seq | string trim)
    assert_contains "$bind_def" "end-selection" "$seq in default mode collapses selection"
    assert_contains "$bind_def" "repaint-mode" "$seq in default mode repaints mode"
end

for seq in g,h g,l g,g g,e left right home end
    set -l bind_vis (bind -M visual $seq | string trim)
    if string match -q "*end-selection*" -- "$bind_vis"
        echo "  ✗ FAIL: $seq in visual mode must not collapse selection ($bind_vis)"
        set -g failed (math $failed + 1)
    else
        echo "  ✓ PASS: $seq in visual mode extends selection without end-selection"
        set -g passed (math $passed + 1)
    end
end

if type -q python3
    set -l pty_goto_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

state_hook = r"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
for m in insert default visual
    bind -M $m ctrl-g '\''printf "\\nGT BUF=[%s] SEL=[%s] POS=[%s] MODE=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(string join "\\\\n" -- (commandline -s))" "$(commandline -C)" "$fish_bind_mode"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.05):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"P> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit("PTY Goto prompt timeout")
buf = b""

steps = [
    # 1: w then gh collapses selection and moves to col 0
    (b"echo hello world", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"gh", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 2: w then gl collapses selection and moves to EOL
    (b"i", 0.04), (b"echo hello world", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"gl", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: w then gs collapses selection and moves to first non-whitespace
    (b"i", 0.04), (b"  echo hello", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"w", 0.05), (b"gs", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4: w then Right collapses selection and moves 1 char right
    (b"i", 0.04), (b"echo hello world", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"\x1b[C", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 5: w then Left collapses selection and moves 1 char left
    (b"i", 0.04), (b"echo hello world", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"\x1b[D", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 6: w then Home collapses selection and moves to col 0
    (b"i", 0.04), (b"echo hello world", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"\x1b[H", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 7: w then End collapses selection and moves to EOL
    (b"i", 0.04), (b"echo hello world", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"\x1b[F", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 8: multiline w then ge collapses selection and moves to buffer end
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"gg", 0.04), (b"w", 0.05), (b"ge", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 9: multiline w then gg collapses selection and moves to buffer start
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"w", 0.05), (b"gg", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 10: multiline w then gt collapses selection and moves to buffer top
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"w", 0.05), (b"gt", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 11: multiline w then gb collapses selection and moves to buffer bottom
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"gg", 0.04), (b"w", 0.05), (b"gb", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 12: visual mode Right extends selection
    (b"i", 0.04), (b"echo hello world", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"v", 0.04), (b"\x1b[C", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 13: visual mode End extends selection from w
    (b"i", 0.04), (b"echo hello world", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"w", 0.05), (b"v", 0.04), (b"\x1b[F", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 14: visual mode gs extends selection to first non-whitespace
    (b"i", 0.04), (b"  echo hello", 0.05), (b"\x1b", 0.08), (b"gl", 0.04), (b"v", 0.04), (b"gs", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 15: visual mode ge extends selection across lines
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"gg", 0.04), (b"v", 0.04), (b"ge", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l gt_states (string match -r -a 'GT BUF=\[[^\]]*\] SEL=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\]' -- "$pty_goto_out")
    assert_equal (count $gt_states) "15" "PTY Goto/Nav: Captured all 15 checkpoints"
    if test (count $gt_states) -ge 15
        assert_equal "$gt_states[1]" 'GT BUF=[echo hello world] SEL=[] POS=[0] MODE=[default]' "PTY: w then gh collapses selection and moves to col 0"
        assert_equal "$gt_states[2]" 'GT BUF=[echo hello world] SEL=[] POS=[15] MODE=[default]' "PTY: w then gl collapses selection and moves to EOL"
        assert_equal "$gt_states[3]" 'GT BUF=[  echo hello] SEL=[] POS=[2] MODE=[default]' "PTY: w then gs collapses selection and moves to first non-whitespace"
        assert_equal "$gt_states[4]" 'GT BUF=[echo hello world] SEL=[] POS=[5] MODE=[default]' "PTY: w then Right collapses selection and moves right"
        assert_equal "$gt_states[5]" 'GT BUF=[echo hello world] SEL=[] POS=[3] MODE=[default]' "PTY: w then Left collapses selection and moves left"
        assert_equal "$gt_states[6]" 'GT BUF=[echo hello world] SEL=[] POS=[0] MODE=[default]' "PTY: w then Home collapses selection and moves to col 0"
        assert_equal "$gt_states[7]" 'GT BUF=[echo hello world] SEL=[] POS=[15] MODE=[default]' "PTY: w then End collapses selection and moves to EOL"
        assert_equal "$gt_states[8]" 'GT BUF=[line1\nline2] SEL=[] POS=[10] MODE=[default]' "PTY: multiline w then ge collapses selection and moves to buffer end"
        assert_equal "$gt_states[9]" 'GT BUF=[line1\nline2] SEL=[] POS=[0] MODE=[default]' "PTY: multiline w then gg collapses selection and moves to buffer start"
        assert_equal "$gt_states[10]" 'GT BUF=[line1\nline2] SEL=[] POS=[0] MODE=[default]' "PTY: multiline w then gt collapses selection and moves to buffer top"
        assert_equal "$gt_states[11]" 'GT BUF=[line1\nline2] SEL=[] POS=[10] MODE=[default]' "PTY: multiline w then gb collapses selection and moves to buffer bottom"
        assert_equal "$gt_states[12]" 'GT BUF=[echo hello world] SEL=[ec] POS=[1] MODE=[visual]' "PTY: visual Right extends selection"
        assert_equal "$gt_states[13]" 'GT BUF=[echo hello world] SEL=[echo hello world] POS=[15] MODE=[visual]' "PTY: visual End extends selection from w"
        assert_equal "$gt_states[14]" 'GT BUF=[  echo hello] SEL=[echo hello] POS=[2] MODE=[visual]' "PTY: visual gs extends selection to first non-whitespace"
        assert_equal "$gt_states[15]" 'GT BUF=[line1\nline2] SEL=[line1\nline2] POS=[10] MODE=[visual]' "PTY: visual ge extends selection across lines"
    end
else
    echo "  SKIP: python3 not available for Goto & Arrow/Home/End interactive PTY tests"
end

# ==============================================================================
# --- Testing Empty-Buffer d / c Register Preservation ---
# ==============================================================================
echo
echo "--- Testing Empty-Buffer d / c Register Preservation ---"

set -l test_empty_del_regs (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    set -g clip_calls 0
    function fish_clipboard_copy
        set -g clip_calls (math \$clip_calls + 1)
    end
    __fish_helix_set_register 'a' 'saved_named'
    __fish_helix_set_register '\"' 'saved_default'
    commandline -r ''
    commandline -C 0
    __fish_helix_delete
    __fish_helix_delete 'a'
    __fish_helix_delete '+'
    printf '%s:%s:%s:%s\n' \"\$(__fish_helix_get_register '\"')\" \"\$(__fish_helix_get_register 'a')\" \"\$clip_calls\" \"\$fish_bind_mode\"
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_empty_del_regs" "saved_default:saved_named:0:default" "__fish_helix_delete on empty buffer preserves default, named, and clipboard registers"

set -l test_empty_chg_regs (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    set -g clip_calls 0
    function fish_clipboard_copy
        set -g clip_calls (math \$clip_calls + 1)
    end
    __fish_helix_set_register 'a' 'saved_named'
    __fish_helix_set_register '\"' 'saved_default'
    commandline -r ''
    commandline -C 0
    __fish_helix_change
    set -l mode1 \$fish_bind_mode
    set fish_bind_mode default
    __fish_helix_change 'a'
    set -l mode2 \$fish_bind_mode
    set fish_bind_mode default
    __fish_helix_change '+'
    printf '%s:%s:%s:%s:%s:%s\n' \"\$(__fish_helix_get_register '\"')\" \"\$(__fish_helix_get_register 'a')\" \"\$clip_calls\" \"\$mode1\" \"\$mode2\" \"\$fish_bind_mode\"
" 2>&1 | tail -n 1 | string trim)
assert_equal "$test_empty_chg_regs" "saved_default:saved_named:0:insert:insert:insert" "__fish_helix_change on empty buffer preserves registers and enters insert mode"

if type -q python3
    set -l pty_empty_dc_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

state_hook = r"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
for m in insert default visual
    bind -M $m ctrl-g '\''printf "\\nEDC BUF=[%s] POS=[%s] MODE=[%s] DEF=[%s] REGA=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(commandline -C)" "$fish_bind_mode" "$__fish_helix_reg_default" "$__fish_helix_reg_a"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.05):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"P> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit("PTY EDC prompt timeout")
buf = b""

steps = [
    # 1: Yank "saved" into default register, clear line, press d on empty buffer, then p
    (b"saved", 0.05), (b"\x1b", 0.08), (b"%y", 0.06), (b"\x03", 0.06), (b"d", 0.06), (b"p", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 2: Yank "named" into "a, clear line, press "ad on empty buffer, then "ap
    (b"i", 0.04), (b"named", 0.05), (b"\x1b", 0.08), (b"%\"ay", 0.06), (b"\x03", 0.06), (b"\"ad", 0.06), (b"\"ap", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: Press c on empty buffer -> enters insert mode while preserving default and named registers
    (b"c", 0.06), (b"\x07", 0.08), (b"\x1b", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l edc_states (string match -r -a 'EDC BUF=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\] DEF=\[[^\]]*\] REGA=\[[^\]]*\]' -- "$pty_empty_dc_out")
    assert_equal (count $edc_states) "3" "PTY Empty d/c: Captured all 3 checkpoints"
    if test (count $edc_states) -ge 3
        assert_equal "$edc_states[1]" 'EDC BUF=[saved] POS=[4] MODE=[default] DEF=[saved] REGA=[]' "PTY: d on empty buffer preserves default register for subsequent p"
        assert_equal "$edc_states[2]" 'EDC BUF=[named] POS=[4] MODE=[default] DEF=[named] REGA=[named]' "PTY: \"ad on empty buffer preserves named and default registers for \"ap"
        assert_equal "$edc_states[3]" 'EDC BUF=[] POS=[0] MODE=[insert] DEF=[named] REGA=[named]' "PTY: c on empty buffer enters insert mode without clobbering registers"
    end
else
    echo "  SKIP: python3 not available for empty-buffer d/c interactive PTY tests"
end


# ==============================================================================
# --- Testing Normal/Select Mode Preservation (x, %, mi/ma, X, Alt-x, >/<, ;, J) ---
# ==============================================================================
echo
echo "--- Testing Normal/Select Mode Preservation (Helix Alignment) ---"

# Static binding checks
set -l bind_pct_def (bind -M default % | string trim)
if string match -q -- "*fish_bind_mode visual*" "$bind_pct_def"
    echo "  ✗ FAIL: % in default mode must not switch to visual mode"
    set failed (math $failed + 1)
else
    echo "  ✓ PASS: % in default mode does not force visual mode"
    set passed (math $passed + 1)
end

set -l bind_vis_semi_raw (bind -M visual ';' | string trim)
if string match -q -- "*fish_bind_mode default*" "$bind_vis_semi_raw"
    echo "  ✗ FAIL: ; in visual mode must preserve visual mode"
    set failed (math $failed + 1)
else
    echo "  ✓ PASS: ; in visual mode preserves visual mode"
    set passed (math $passed + 1)
end

if type -q python3
    set -l pty_mode_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

state_hook = r"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
for m in insert default visual
    bind -M $m ctrl-g '\''printf "\\nHM BUF=[%s] SEL=[%s] POS=[%s] MODE=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(string join "\\\\n" -- (commandline -s))" "$(commandline -C)" "$fish_bind_mode"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.05):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"P> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit("PTY HM prompt timeout")
buf = b""

steps = [
    # 1: x stays in default mode
    (b"alpha beta", 0.05), (b"\x1b", 0.08), (b"ghx", 0.06), (b"\x07", 0.08),
    # 2: following h after x collapses selection instead of extending
    (b"h", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: multiline x then w starts a new selection on line 2 instead of extending line 1
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"ggxw", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4: % stays in default mode, following h collapses
    (b"i", 0.04), (b"alpha beta", 0.05), (b"\x1b", 0.08), (b"%", 0.06), (b"\x07", 0.08),
    (b"h", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 6-10: mi( / ma( inside "x (foo bar)"
    (b"i", 0.04), (b"x (foo bar)", 0.05), (b"\x1b", 0.08), (b"hhmi(", 0.06), (b"\x07", 0.08),
    (b"w", 0.06), (b"\x07", 0.08),
    (b"hhhmi(l", 0.06), (b"\x07", 0.08),
    (b"hma(", 0.06), (b"\x07", 0.08),
    (b"hhhvmi(", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 11: v mi" on empty "" preserves visual mode
    (b"i", 0.04), (b"\"\"", 0.05), (b"\x1b", 0.08), (b"vmi\"", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 12: X stays in default mode
    (b"i", 0.04), (b"alpha beta", 0.05), (b"\x1b", 0.08), (b"ghX", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 13-14: Alt-x preserves default mode (non-empty) and visual mode (sub-line)
    (b"i", 0.04), (b"line1", 0.05), (b"\x1b", 0.08), (b"x\x1bx", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"line1", 0.05), (b"\x1b", 0.08), (b"ghvl\x1bx", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 15-18: > and < return to default mode from both normal-selection and visual-selection
    (b"i", 0.04), (b"echo 1", 0.05), (b"\x1b", 0.08), (b"x>", 0.06), (b"\x07", 0.08),
    (b"x<", 0.06), (b"\x07", 0.08),
    (b"vx>", 0.06), (b"\x07", 0.08),
    (b"vx<", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 19-21: v ;, v J, and v Alt-J preserve visual mode
    (b"i", 0.04), (b"hello world", 0.05), (b"\x1b", 0.08), (b"ghvw;", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"a\x1b\rb", 0.05), (b"\x1b", 0.08), (b"ggvxJ", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"a\x1b\rb", 0.05), (b"\x1b", 0.08), (b"ggvx\x1bJ", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l hm_states (string match -r -a 'HM BUF=\[[^\]]*\] SEL=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\]' -- "$pty_mode_out")
    assert_equal (count $hm_states) "21" "PTY Helix Mode Alignment: Captured all 21 checkpoints"
    if test (count $hm_states) -ge 21
        assert_equal "$hm_states[1]" 'HM BUF=[alpha beta] SEL=[alpha beta] POS=[9] MODE=[default]' "PTY: x selects line and stays in default mode"
        assert_equal "$hm_states[2]" 'HM BUF=[alpha beta] SEL=[] POS=[8] MODE=[default]' "PTY: h after x collapses selection instead of extending"
        assert_equal "$hm_states[3]" 'HM BUF=[line1\nline2] SEL=[line2] POS=[10] MODE=[default]' "PTY: w after x starts new selection on line 2 instead of extending"
        assert_equal "$hm_states[4]" 'HM BUF=[alpha beta] SEL=[alpha beta] POS=[9] MODE=[default]' "PTY: % selects buffer and stays in default mode"
        assert_equal "$hm_states[5]" 'HM BUF=[alpha beta] SEL=[] POS=[8] MODE=[default]' "PTY: h after % collapses selection instead of extending"
        assert_equal "$hm_states[6]" 'HM BUF=[x (foo bar)] SEL=[foo bar] POS=[9] MODE=[default]' "PTY: mi( inside x (foo bar) stays in default mode"
        assert_equal "$hm_states[7]" 'HM BUF=[x (foo bar)] SEL=[)] POS=[10] MODE=[default]' "PTY: w after mi( starts new selection on )"
        assert_equal "$hm_states[8]" 'HM BUF=[x (foo bar)] SEL=[] POS=[10] MODE=[default]' "PTY: l after mi( collapses selection instead of extending"
        assert_equal "$hm_states[9]" 'HM BUF=[x (foo bar)] SEL=[(foo bar)] POS=[10] MODE=[default]' "PTY: ma( selects around parens and stays in default mode"
        assert_equal "$hm_states[10]" 'HM BUF=[x (foo bar)] SEL=[foo bar] POS=[9] MODE=[visual]' "PTY: v mi( preserves visual mode"
        assert_equal "$hm_states[11]" 'HM BUF=[""] SEL=[] POS=[1] MODE=[visual]' "PTY: v mi\" on empty quotes preserves visual mode"
        assert_equal "$hm_states[12]" 'HM BUF=[alpha beta] SEL=[alpha beta] POS=[9] MODE=[default]' "PTY: X selects line bounds and stays in default mode"
        assert_equal "$hm_states[13]" 'HM BUF=[line1] SEL=[line1] POS=[4] MODE=[default]' "PTY: x Alt-x stays in default mode"
        assert_equal "$hm_states[14]" 'HM BUF=[line1] SEL=[] POS=[1] MODE=[visual]' "PTY: v l Alt-x preserves visual mode"
        assert_equal "$hm_states[15]" 'HM BUF=[    echo 1] SEL=[    echo 1] POS=[9] MODE=[default]' "PTY: x > indents and stays in default mode"
        assert_equal "$hm_states[16]" 'HM BUF=[echo 1] SEL=[echo 1] POS=[5] MODE=[default]' "PTY: x < unindents and stays in default mode"
        assert_equal "$hm_states[17]" 'HM BUF=[    echo 1] SEL=[    echo 1] POS=[9] MODE=[default]' "PTY: v x > indents and returns to default mode"
        assert_equal "$hm_states[18]" 'HM BUF=[echo 1] SEL=[echo 1] POS=[5] MODE=[default]' "PTY: v x < unindents and returns to default mode"
        assert_equal "$hm_states[19]" 'HM BUF=[hello world] SEL=[] POS=[5] MODE=[visual]' "PTY: v w ; collapses selection while staying in visual mode"
        assert_equal "$hm_states[20]" 'HM BUF=[a b] SEL=[] POS=[0] MODE=[visual]' "PTY: v x J joins lines while staying in visual mode"
        assert_equal "$hm_states[21]" 'HM BUF=[ab] SEL=[] POS=[0] MODE=[visual]' "PTY: v x Alt-J joins lines without space while staying in visual mode"
    end
else
    echo "  SKIP: python3 not available for Helix mode preservation PTY tests"
end


# ==============================================================================
# --- Testing Selection Retention on Esc/v/y & Insert Transitions (Helix) ---
# ==============================================================================
echo
echo "--- Testing Selection Retention (Esc/v/y) & Insert Transitions ---"

for m_seq in "default escape" "default ctrl-[" "visual v" "visual escape" "visual ctrl-["
    set -l parts (string split ' ' -- $m_seq)
    set -l b_mode $parts[1]
    set -l b_key $parts[2]
    set -l b_out (bind -M $b_mode $b_key | string trim)
    if string match -q -- "*end-selection*" "$b_out"
        echo "  ✗ FAIL: $b_mode $b_key must not drop selection via end-selection"
        set failed (math $failed + 1)
    else
        echo "  ✓ PASS: $b_mode $b_key preserves active selection"
        set passed (math $passed + 1)
    end
end

set -l bind_vis_spy (bind -M visual ' ',y | string trim)
if string match -q -- "*end-selection*" "$bind_vis_spy"
    echo "  ✗ FAIL: visual ' ',y must not drop selection via end-selection"
    set failed (math $failed + 1)
else
    echo "  ✓ PASS: visual ' ',y preserves active selection"
    set passed (math $passed + 1)
end

set -l bind_vis_gt (bind -M visual g,t | string trim)
assert_contains "$bind_vis_gt" "beginning-of-buffer" "gt in visual mode extends to buffer start"

set -l bind_vis_gb (bind -M visual g,b | string trim)
assert_contains "$bind_vis_gb" "end-of-buffer" "gb in visual mode extends to buffer end"

set -l bind_rep_esc (bind -M replace_one escape | string trim)
assert_contains "$bind_rep_esc" "__fish_helix_cancel_replace" "escape in replace_one uses __fish_helix_cancel_replace"

if type -q python3
    set -l pty_sel_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

state_hook = r"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
for m in insert default visual replace_one
    bind -M $m ctrl-g '\''printf "\\nSR BUF=[%s] SEL=[%s] POS=[%s] MODE=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(string join "\\\\n" -- (commandline -s))" "$(commandline -C)" "$fish_bind_mode"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.05):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"P> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit("PTY SR prompt timeout")
buf = b""

steps = [
    # 1: gh v l l Esc -> normal mode, foo still selected
    (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghvll\x1b", 0.08), (b"\x07", 0.08),
    # 2: second Esc in default mode keeps selection
    (b"\x1b", 0.08), (b"\x07", 0.08),
    # 3: ; in default mode collapses selection
    (b";", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4: gh v l l Ctrl-[ -> normal mode, foo still selected
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghvll\x1b", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 5: gh v l l v -> normal mode, foo still selected
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghvllv", 0.06), (b"\x07", 0.08),
    # 6: v l l extends kept selection
    (b"vll", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 7: v w y returns to default mode and keeps selection
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghvwy", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 8: gh v l l i X -> collapses to selection start (Xfoo bar)
    (b"i", 0.04), (b"foo bar", 0.05), (b"\x1b", 0.08), (b"ghvlliX", 0.06), (b"\x07", 0.08), (b"\x1b", 0.08), (b"\x03", 0.06),
    # 9: backward gh l l v h h a X -> collapses after selection end (fooX bar)
    (b"i", 0.04), (b"foo bar", 0.05), (b"\x1b", 0.08), (b"ghllvhhaX", 0.06), (b"\x07", 0.08), (b"\x1b", 0.08), (b"\x03", 0.06),
    # 10: default mode selection gh w i X -> collapses to selection start
    (b"i", 0.04), (b"foo bar", 0.05), (b"\x1b", 0.08), (b"ghwiX", 0.06), (b"\x07", 0.08), (b"\x1b", 0.08), (b"\x03", 0.06),
    # 11: default mode selection gh w A X -> collapses selection and appends at EOL
    (b"i", 0.04), (b"foo bar", 0.05), (b"\x1b", 0.08), (b"ghwAX", 0.06), (b"\x07", 0.08), (b"\x1b", 0.08), (b"\x03", 0.06),
    # 12: visual mode gh v l o X -> collapses selection and opens line below
    (b"i", 0.04), (b"foo bar", 0.05), (b"\x1b", 0.08), (b"ghvloX", 0.06), (b"\x07", 0.08), (b"\x1b", 0.08), (b"\x03", 0.06),
    # 13: gh v l l r Esc -> restores visual mode with foo selected
    (b"i", 0.04), (b"foo bar", 0.05), (b"\x1b", 0.08), (b"ghvllr\x1b", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 14: visual gg v gb -> extends selection to end of buffer
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"ggvgb", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l sr_states (string match -r -a 'SR BUF=\[[^\]]*\] SEL=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\]' -- "$pty_sel_out")
    assert_equal (count $sr_states) "14" "PTY Selection Retention: Captured all 14 checkpoints"
    if test (count $sr_states) -ge 14
        assert_equal "$sr_states[1]" 'SR BUF=[foo bar baz] SEL=[foo] POS=[2] MODE=[default]' "PTY: gh v l l Esc returns to default mode and keeps selection"
        assert_equal "$sr_states[2]" 'SR BUF=[foo bar baz] SEL=[foo] POS=[2] MODE=[default]' "PTY: second Esc in default mode keeps selection"
        assert_equal "$sr_states[3]" 'SR BUF=[foo bar baz] SEL=[] POS=[2] MODE=[default]' "PTY: ; in default mode collapses selection"
        assert_equal "$sr_states[4]" 'SR BUF=[foo bar baz] SEL=[foo] POS=[2] MODE=[default]' "PTY: gh v l l Ctrl-[ returns to default mode and keeps selection"
        assert_equal "$sr_states[5]" 'SR BUF=[foo bar baz] SEL=[foo] POS=[2] MODE=[default]' "PTY: gh v l l v returns to default mode and keeps selection"
        assert_equal "$sr_states[6]" 'SR BUF=[foo bar baz] SEL=[foo b] POS=[4] MODE=[visual]' "PTY: v l l extends kept selection"
        assert_equal "$sr_states[7]" 'SR BUF=[foo bar baz] SEL=[foo ] POS=[3] MODE=[default]' "PTY: v w y returns to default mode and keeps selection"
        assert_equal "$sr_states[8]" 'SR BUF=[Xfoo bar] SEL=[] POS=[1] MODE=[insert]' "PTY: gh v l l i collapses to selection start and enters insert"
        assert_equal "$sr_states[9]" 'SR BUF=[fooX bar] SEL=[] POS=[4] MODE=[insert]' "PTY: backward gh l l v h h a collapses after selection end"
        assert_equal "$sr_states[10]" 'SR BUF=[Xfoo bar] SEL=[] POS=[1] MODE=[insert]' "PTY: default mode selection gh w i collapses to selection start"
        assert_equal "$sr_states[11]" 'SR BUF=[foo barX] SEL=[] POS=[8] MODE=[insert]' "PTY: default mode selection gh w A collapses selection and appends at EOL"
        assert_equal "$sr_states[12]" 'SR BUF=[foo bar\nX] SEL=[] POS=[9] MODE=[insert]' "PTY: visual gh v l o collapses selection and opens line below"
        assert_equal "$sr_states[13]" 'SR BUF=[foo bar] SEL=[foo] POS=[2] MODE=[visual]' "PTY: gh v l l r Esc restores visual mode with selection intact"
        assert_equal "$sr_states[14]" 'SR BUF=[line1\nline2] SEL=[line1\nline2] POS=[10] MODE=[visual]' "PTY: visual gg v gb extends selection to end of buffer"
    end
else
    echo "  SKIP: python3 not available for selection retention PTY tests"
end


# ==============================================================================
# --- Testing Word End (e/E) & w/W/b/B Helix Alignment (Interactive PTY) ---
# ==============================================================================
echo
echo "--- Testing Word End (e/E) & w/W/b/B Helix Alignment (PTY) ---"

if type -q python3
    set -l pty_we_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

state_hook = r"""
set -g fish_autosuggestion_enabled 0
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
for m in insert default visual
    bind -M $m ctrl-g '\''printf "\\nWE BUF=[%s] SEL=[%s] POS=[%s] MODE=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(string join "\\\\n" -- (commandline -s))" "$(commandline -C)" "$fish_bind_mode"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.05):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"P> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit("PTY WE prompt timeout")
buf = b""

steps = [
    # 1-2: reported bug: gh l l e selects " bar" (not "o bar"), then e selects " baz"
    (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghlle", 0.06), (b"\x07", 0.08), (b"e", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: gh e e selects " bar"
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghee", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4-5: E twin: gh l l E and gh E E select " bar"
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghllE", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghEE", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 6-7: counts 2e and 2E
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"gh2e", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"gh2E", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 8-12: visual mode e/E
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghllve", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghvlle", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghv2e", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"glvhhhe", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghvEE", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 13-15: single-char words a b c (gh e, e, gh v e)
    (b"i", 0.04), (b"a b c", 0.05), (b"\x1b", 0.08), (b"ghe", 0.06), (b"\x07", 0.08), (b"e", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"a b c", 0.05), (b"\x1b", 0.08), (b"ghve", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 16-19: underscore & punct FOO_BAR=baz
    (b"i", 0.04), (b"FOO_BAR=baz", 0.05), (b"\x1b", 0.08), (b"ghe", 0.06), (b"\x07", 0.08), (b"e", 0.06), (b"\x07", 0.08), (b"e", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"FOO_BAR=baz", 0.05), (b"\x1b", 0.08), (b"ghve", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 20-22: punct, trailing spaces, EOL
    (b"i", 0.04), (b"foo.bar", 0.05), (b"\x1b", 0.08), (b"ghlle", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"foo   ", 0.05), (b"\x1b", 0.08), (b"ghlle", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"foo bar", 0.05), (b"\x1b", 0.08), (b"gle", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 23-28: item 2 w/W/b/B alignment edge cases
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghllllbw", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghew", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghwwb", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"ghlllb", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"foo bar baz", 0.05), (b"\x1b", 0.08), (b"gl2b", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    (b"i", 0.04), (b"foo.bar", 0.05), (b"\x1b", 0.08), (b"ghwwb", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l we_states (string match -r -a 'WE BUF=\[[^\]]*\] SEL=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\]' -- "$pty_we_out")
    assert_equal (count $we_states) "28" "PTY Word End & w/W/b/B: Captured all 28 checkpoints"
    if test (count $we_states) -ge 28
        assert_equal "$we_states[1]"  'WE BUF=[foo bar baz] SEL=[ bar] POS=[6] MODE=[default]' "PTY: gh l l e from end of word selects ' bar'"
        assert_equal "$we_states[2]"  'WE BUF=[foo bar baz] SEL=[ baz] POS=[10] MODE=[default]' "PTY: subsequent e from end of bar selects ' baz'"
        assert_equal "$we_states[3]"  'WE BUF=[foo bar baz] SEL=[ bar] POS=[6] MODE=[default]' "PTY: gh e e selects ' bar'"
        assert_equal "$we_states[4]"  'WE BUF=[foo bar baz] SEL=[ bar] POS=[6] MODE=[default]' "PTY: gh l l E selects ' bar'"
        assert_equal "$we_states[5]"  'WE BUF=[foo bar baz] SEL=[ bar] POS=[6] MODE=[default]' "PTY: gh E E selects ' bar'"
        assert_equal "$we_states[6]"  'WE BUF=[foo bar baz] SEL=[ bar] POS=[6] MODE=[default]' "PTY: gh 2e selects ' bar'"
        assert_equal "$we_states[7]"  'WE BUF=[foo bar baz] SEL=[ bar] POS=[6] MODE=[default]' "PTY: gh 2E selects ' bar'"
        assert_equal "$we_states[8]"  'WE BUF=[foo bar baz] SEL=[o bar] POS=[6] MODE=[visual]' "PTY: gh l l v e extends visual selection to end of bar"
        assert_equal "$we_states[9]"  'WE BUF=[foo bar baz] SEL=[foo bar] POS=[6] MODE=[visual]' "PTY: gh v l l e extends visual selection from end of foo to bar"
        assert_equal "$we_states[10]" 'WE BUF=[foo bar baz] SEL=[foo bar] POS=[6] MODE=[visual]' "PTY: gh v 2e extends visual selection across two words"
        assert_equal "$we_states[11]" 'WE BUF=[foo bar baz] SEL=[z] POS=[10] MODE=[visual]' "PTY: gl v h h h e moves backward visual selection to word end"
        assert_equal "$we_states[12]" 'WE BUF=[foo bar baz] SEL=[foo bar] POS=[6] MODE=[visual]' "PTY: gh v E E extends visual selection across two BIGWORDs"
        assert_equal "$we_states[13]" 'WE BUF=[a b c] SEL=[ b] POS=[2] MODE=[default]' "PTY: single-char words gh e selects ' b'"
        assert_equal "$we_states[14]" 'WE BUF=[a b c] SEL=[ c] POS=[4] MODE=[default]' "PTY: single-char words second e selects ' c'"
        assert_equal "$we_states[15]" 'WE BUF=[a b c] SEL=[a b] POS=[2] MODE=[visual]' "PTY: single-char words gh v e selects 'a b'"
        assert_equal "$we_states[16]" 'WE BUF=[FOO_BAR=baz] SEL=[FOO_BAR] POS=[6] MODE=[default]' "PTY: FOO_BAR=baz gh e selects FOO_BAR"
        assert_equal "$we_states[17]" 'WE BUF=[FOO_BAR=baz] SEL=[=] POS=[7] MODE=[default]' "PTY: FOO_BAR=baz second e selects ="
        assert_equal "$we_states[18]" 'WE BUF=[FOO_BAR=baz] SEL=[baz] POS=[10] MODE=[default]' "PTY: FOO_BAR=baz third e selects baz"
        assert_equal "$we_states[19]" 'WE BUF=[FOO_BAR=baz] SEL=[FOO_BAR] POS=[6] MODE=[visual]' "PTY: FOO_BAR=baz gh v e selects FOO_BAR"
        assert_equal "$we_states[20]" 'WE BUF=[foo.bar] SEL=[.] POS=[3] MODE=[default]' "PTY: foo.bar gh l l e selects ."
        assert_equal "$we_states[21]" 'WE BUF=[foo   ] SEL=[   ] POS=[5] MODE=[default]' "PTY: trailing spaces gh l l e selects trailing spaces"
        assert_equal "$we_states[22]" 'WE BUF=[foo bar] SEL=[r] POS=[6] MODE=[default]' "PTY: gl e at EOL selects last char r"
        assert_equal "$we_states[23]" 'WE BUF=[foo bar baz] SEL=[foo ] POS=[3] MODE=[default]' "PTY: gh l l l l b w steps from cursor 0 selecting 'foo '"
        assert_equal "$we_states[24]" 'WE BUF=[foo bar baz] SEL=[o ] POS=[3] MODE=[default]' "PTY: gh e w steps from cursor on last o selecting 'o '"
        assert_equal "$we_states[25]" 'WE BUF=[foo bar baz] SEL=[bar ] POS=[4] MODE=[default]' "PTY: gh w w b steps back from space cursor selecting 'bar '"
        assert_equal "$we_states[26]" 'WE BUF=[foo bar baz] SEL=[foo ] POS=[0] MODE=[default]' "PTY: gh l l l b from single space includes space"
        assert_equal "$we_states[27]" 'WE BUF=[foo bar baz] SEL=[bar ] POS=[4] MODE=[default]' "PTY: gl 2b selects 'bar '"
        assert_equal "$we_states[28]" 'WE BUF=[foo.bar] SEL=[foo] POS=[0] MODE=[default]' "PTY: foo.bar gh w w b excludes punct and selects foo"
    end
else
    echo "  SKIP: python3 not available for Word End (e/E) PTY tests"
end

# ==============================================================================
# --- Testing Indent/Unindent Bounds, gl/End Autosuggestion Safety & Jump Mode ---
# ==============================================================================
echo
echo "--- Testing Indent/Unindent Bounds, gl/End Autosuggestion Safety & Jump Mode ---"

# 1. Binding & cursor checks
set -l bind_end_def (bind -M default end | string trim)
assert_contains "$bind_end_def" "__fish_helix_goto_line_end" "end in default mode uses __fish_helix_goto_line_end"
if string match -q "*end-of-line*" -- "$bind_end_def"
    echo "  ✗ FAIL: end in default mode must not invoke end-of-line"
    set failed (math $failed + 1)
else
    echo "  ✓ PASS: end in default mode avoids end-of-line autosuggestion acceptance"
    set passed (math $passed + 1)
end

set -l bind_end_vis (bind -M visual end | string trim)
assert_contains "$bind_end_vis" "__fish_helix_goto_line_end" "end in visual mode uses __fish_helix_goto_line_end"

set -l bind_alt_dot (bind -M default \e. | string trim)
assert_contains "$bind_alt_dot" "__fish_helix_repeat_jump forward" "Alt-. in default mode uses __fish_helix_repeat_jump forward"
set -l bind_alt_comma (bind -M default \e, | string trim)
assert_contains "$bind_alt_comma" "__fish_helix_repeat_jump reverse" "Alt-, in default mode uses __fish_helix_repeat_jump reverse"

set -l jump_mode_binds (bind -M helix_jump)
set -l jump_bind_count (count $jump_mode_binds)
set -l jump_wild (bind -M helix_jump '' | string trim)
assert_contains "$jump_wild" "get-key" "helix_jump minor mode uses Fish 4 get-key wildcard binding"
if test $jump_bind_count -le 10
    echo "  ✓ PASS: Minor mode helix_jump uses minimal bindings ($jump_bind_count <= 10)"
    set passed (math $passed + 1)
else
    echo "  ✗ FAIL: Minor mode helix_jump has too many bindings ($jump_bind_count)"
    set failed (math $failed + 1)
end

set -l jump_cursor_out (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_cursor.fish
    fish_helix_cursor
    function __fish_cursor_xterm --argument-names shape; echo SHAPE:\$shape; end
    __fish_helix_cursor fish_cursor_helix_jump
" 2>&1 | string match -r 'SHAPE:[a-z]+' | head -n 1 | string replace 'SHAPE:' '')
assert_equal "$jump_cursor_out" "underscore" "fish_helix_cursor styles helix_jump with underscore cursor"

# 2. Functional unit checks
set -l test_indent_incl_line1 (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    set -g fish_cursor_selection_mode inclusive
    commandline -r (printf '%s\n%s' 'echo 1' 'echo 2')
    function commandline
        if contains -- --selection-start \$argv
            echo 0
            return 0
        else if contains -- --selection-end \$argv
            echo 7
            return 0
        end
        builtin commandline \$argv
    end
    __fish_helix_indent
    builtin commandline -b
" 2>&1 | tail -n 2)
set -l expected_indent_incl (printf '%s\n%s' '    echo 1' 'echo 2')
assert_equal "$test_indent_incl_line1" "$expected_indent_incl" "__fish_helix_indent with exclusive --selection-end at line 2 start only indents line 1"

set -l test_indent_subline (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    set -g fish_cursor_selection_mode inclusive
    builtin commandline -r 'echo 1'
    set -g cs_calls
    function commandline
        if contains -- --selection-start \$argv
            echo 2
            return 0
        else if contains -- --selection-end \$argv
            echo 4
            return 0
        else if test \"x\$argv[1]\" = 'x-C'; and test (count \$argv) -ge 2
            set -g -a cs_calls \$argv[2]
        end
        builtin commandline \$argv
    end
    __fish_helix_indent
    printf '%s|%s\n' \"\$(builtin commandline -b)\" (string join ',' -- \$cs_calls)
" 2>&1 | tail -n 1)
assert_equal "$test_indent_subline" "    echo 1|6,7" "__fish_helix_indent shifts mid-line selection start and end by indent width"

set -l test_unindent_empty (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    set -g fish_cursor_selection_mode inclusive
    commandline -r '    '
    commandline -C 2
    __fish_helix_unindent
    printf '%s|%s\n' \"\$(commandline -b)\" \"\$(commandline -C)\"
" 2>&1 | tail -n 1)
assert_equal "$test_unindent_empty" "|0" "__fish_helix_unindent emptying whitespace-only buffer clamps cursor to 0"

set -l test_goto_eol_multi (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    set -g fish_cursor_end_mode inclusive
    commandline -r (printf '%s\n%s' 'line1' 'line2')
    commandline -C 0
    __fish_helix_goto_line_end
    commandline -C
" 2>&1 | tail -n 1)
assert_equal "$test_goto_eol_multi" "4" "__fish_helix_goto_line_end stops at last char of current line in multiline buffer"

# 3. Interactive PTY checks (with Fish autosuggestions enabled)
if type -q python3
    set -l pty_ab_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

state_hook = r"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
for m in insert default visual helix_jump
    bind -M $m ctrl-g '\''printf "\\nAB BUF=[%s] SEL=[%s] POS=[%s] MODE=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(string join "\\\\n" -- (commandline -s))" "$(commandline -C)" "$fish_bind_mode"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.06):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"P> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit("PTY AB prompt timeout")
buf = b""

steps = [
    # Seed history so Fish displays autosuggestion "echo xyzzylong" when typing "echo xyz"
    (b"echo xyzzylong\r", 0.15),
    # 1: gl does not accept autosuggestion
    (b"echo xyz", 0.10), (b"\x1b", 0.08), (b"gl", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 2: End does not accept autosuggestion
    (b"i", 0.04), (b"echo xyz", 0.10), (b"\x1b", 0.08), (b"\x1b[F", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: f<Enter> does not accept autosuggestion
    (b"i", 0.04), (b"echo xyz", 0.10), (b"\x1b", 0.08), (b"gh", 0.05), (b"f\r", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4: visual gl does not accept autosuggestion
    (b"i", 0.04), (b"echo xyz", 0.10), (b"\x1b", 0.08), (b"ghvgl", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 5-6: multiline gg gl stops on last char of line 1 and d deletes char, not newline
    (b"i", 0.04), (b"line1\x1b\rline2", 0.06), (b"\x1b", 0.08), (b"gggl", 0.08), (b"\x07", 0.08), (b"d", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 7-8: multiline gg x > indents only line 1 and < unindents back cleanly
    (b"i", 0.04), (b"echo 1\x1b\recho 2", 0.06), (b"\x1b", 0.08), (b"ggx>", 0.08), (b"\x07", 0.08), (b"<", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 9: sub-line indent shifts selection start and end
    (b"i", 0.04), (b"echo 1", 0.06), (b"\x1b", 0.08), (b"ggllvl>", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 10: no-selection unindent on line 2 col 0 stays on line 2 col 0
    (b"i", 0.04), (b"    echo 1\x1b\r  echo 2", 0.06), (b"\x1b", 0.08), (b"gh<", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 11: f miss preserves prior selection
    (b"i", 0.04), (b"foo bar baz", 0.06), (b"\x1b", 0.08), (b"ghwfZ", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 12: count 2fo
    (b"i", 0.04), (b"foo bar baz", 0.06), (b"\x1b", 0.08), (b"gh2fo", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 13-14: Alt+. repeats forward and Alt+, repeats reversed backward
    (b"i", 0.04), (b"axbxcx", 0.06), (b"\x1b", 0.08), (b"ghfx", 0.06), (b"\x1b.", 0.06), (b"\x07", 0.08), (b"\x1b,", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 15-16: t skips adjacent char and Alt+. repeats t forward
    (b"i", 0.04), (b"axbxcx", 0.06), (b"\x1b", 0.08), (b"ghtx", 0.06), (b"\x07", 0.08), (b"\x1b.", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 17-18: F and T backward jumps
    (b"i", 0.04), (b"abxdxe", 0.06), (b"\x1b", 0.08), (b"glFx", 0.06), (b"\x07", 0.08), (b"glTx", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 19-21: visual count 2fx, miss fZ preserves visual selection, f<Esc> restores visual mode
    (b"i", 0.04), (b"axbxcx", 0.06), (b"\x1b", 0.08), (b"ghv2fx", 0.06), (b"\x07", 0.08), (b"fZ", 0.06), (b"\x07", 0.08), (b"f\x1b", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 22-25: regex metachars +, [, UTF-8, and non-char Left arrow abort
    (b"i", 0.04), (b"a+b[c]caf\xc3\xa9", 0.06), (b"\x1b", 0.08), (b"ghf+", 0.06), (b"\x07", 0.08), (b"f[", 0.06), (b"\x07", 0.08), (b"f\xc3\xa9", 0.06), (b"\x07", 0.08), (b"f\x1b[D", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
    # 26-27: visual t<Enter> and F<Enter> jump to EOL/BOL in visual mode
    (b"i", 0.04), (b"a*b c", 0.06), (b"\x1b", 0.08), (b"ghf*", 0.06), (b"vt\r", 0.08), (b"\x07", 0.08), (b"F\r", 0.08), (b"\x07", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l ab_states (string match -r -a 'AB BUF=\[.*\] MODE=\[[a-z_]*\]' -- "$pty_ab_out")
    assert_equal (count $ab_states) "27" "PTY Indent/GotoEnd/Jump: Captured all 27 checkpoints"
    if test (count $ab_states) -ge 27
        assert_equal "$ab_states[1]"  'AB BUF=[echo xyz] SEL=[] POS=[7] MODE=[default]' "PTY: gl does not accept Fish autosuggestion"
        assert_equal "$ab_states[2]"  'AB BUF=[echo xyz] SEL=[] POS=[7] MODE=[default]' "PTY: End does not accept Fish autosuggestion"
        assert_equal "$ab_states[3]"  'AB BUF=[echo xyz] SEL=[echo xyz] POS=[7] MODE=[default]' "PTY: f<Enter> does not accept Fish autosuggestion"
        assert_equal "$ab_states[4]"  'AB BUF=[echo xyz] SEL=[echo xyz] POS=[7] MODE=[visual]' "PTY: visual gl does not accept Fish autosuggestion"
        assert_equal "$ab_states[5]"  'AB BUF=[line1\nline2] SEL=[] POS=[4] MODE=[default]' "PTY: multiline gg gl stops on last char of line 1"
        assert_equal "$ab_states[6]"  'AB BUF=[line\nline2] SEL=[] POS=[4] MODE=[default]' "PTY: multiline gg gl d deletes char, not newline"
        assert_equal "$ab_states[7]"  'AB BUF=[    echo 1\necho 2] SEL=[    echo 1] POS=[10] MODE=[default]' "PTY: gg x > indents only line 1"
        assert_equal "$ab_states[8]"  'AB BUF=[echo 1\necho 2] SEL=[echo 1] POS=[6] MODE=[default]' "PTY: < unindents back cleanly without touching line 2"
        assert_equal "$ab_states[9]"  'AB BUF=[    echo 1] SEL=[ho] POS=[7] MODE=[default]' "PTY: gg l l v l > shifts mid-line selection bounds"
        assert_equal "$ab_states[10]" 'AB BUF=[    echo 1\necho 2] SEL=[] POS=[11] MODE=[default]' "PTY: no-selection < on line 2 col 0 stays on line 2 col 0"
        assert_equal "$ab_states[11]" 'AB BUF=[foo bar baz] SEL=[foo ] POS=[3] MODE=[default]' "PTY: f miss preserves prior selection in default mode"
        assert_equal "$ab_states[12]" 'AB BUF=[foo bar baz] SEL=[foo] POS=[2] MODE=[default]' "PTY: 2fo selects to second occurrence of o"
        assert_equal "$ab_states[13]" 'AB BUF=[axbxcx] SEL=[xbx] POS=[3] MODE=[default]' "PTY: Alt+. repeats forward f jump"
        assert_equal "$ab_states[14]" 'AB BUF=[axbxcx] SEL=[xbx] POS=[1] MODE=[default]' "PTY: Alt+, repeats f jump in reverse direction"
        assert_equal "$ab_states[15]" 'AB BUF=[axbxcx] SEL=[axb] POS=[2] MODE=[default]' "PTY: gh t x skips adjacent x and stops before next x"
        assert_equal "$ab_states[16]" 'AB BUF=[axbxcx] SEL=[bxc] POS=[4] MODE=[default]' "PTY: Alt+. repeats t jump forward"
        assert_equal "$ab_states[17]" 'AB BUF=[abxdxe] SEL=[xe] POS=[4] MODE=[default]' "PTY: gl F x jumps backward to x"
        assert_equal "$ab_states[18]" 'AB BUF=[abxdxe] SEL=[dxe] POS=[3] MODE=[default]' "PTY: gl T x jumps backward till x"
        assert_equal "$ab_states[19]" 'AB BUF=[axbxcx] SEL=[axbx] POS=[3] MODE=[visual]' "PTY: visual 2fx extends selection across two matches"
        assert_equal "$ab_states[20]" 'AB BUF=[axbxcx] SEL=[axbx] POS=[3] MODE=[visual]' "PTY: visual f miss preserves selection and visual mode"
        assert_equal "$ab_states[21]" 'AB BUF=[axbxcx] SEL=[axbx] POS=[3] MODE=[visual]' "PTY: f<Esc> cancels jump and restores visual mode"
        assert_equal "$ab_states[22]" 'AB BUF=[a+b[c]café] SEL=[a+] POS=[1] MODE=[default]' "PTY: f+ escapes regex metacharacter +"
        assert_equal "$ab_states[23]" 'AB BUF=[a+b[c]café] SEL=[+b[] POS=[3] MODE=[default]' "PTY: f[ escapes regex metacharacter ["
        assert_equal "$ab_states[24]" 'AB BUF=[a+b[c]café] SEL=[[c]café] POS=[9] MODE=[default]' "PTY: UTF-8 jump fé matches multi-byte char"
        assert_equal "$ab_states[25]" 'AB BUF=[a+b[c]café] SEL=[[c]café] POS=[9] MODE=[default]' "PTY: non-char Left arrow aborts jump preserving selection"
        assert_equal "$ab_states[26]" 'AB BUF=[a*b c] SEL=[a*b c] POS=[4] MODE=[visual]' "PTY: visual t<Enter> extends selection to EOL"
        assert_equal "$ab_states[27]" 'AB BUF=[a*b c] SEL=[a] POS=[0] MODE=[visual]' "PTY: visual F<Enter> shrinks selection to BOL"
    end
else
    echo "  SKIP: python3 not available for Indent/GotoEnd/Jump PTY tests"
end

echo "--- Testing I (insert_at_line_start) PTY Behavior ---"
if type -q python3
    set -l pty_I_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

state_hook = r"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
for m in insert default visual
    bind -M $m ctrl-g '\''printf "\\nINS_I BUF=[%s] SEL=[%s] POS=[%s] MODE=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(string join "\\\\n" -- (commandline -s))" "$(commandline -C)" "$fish_bind_mode"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

wait_for(b"P> ")

def send(data, pause=0.06):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

steps = [
    # 1: default mode I on indented line inserts at first non-whitespace
    (b"  echo hello", 0.05), (b"\x1b", 0.15), (b"I", 0.05), (b"X", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 2: default mode I with active selection collapses selection and inserts at first non-whitespace
    (b"  echo hello", 0.05), (b"\x1b", 0.15), (b"gh", 0.04), (b"w", 0.05), (b"I", 0.05), (b"X", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: default mode I on unindented line inserts at col 0
    (b"echo hello", 0.05), (b"\x1b", 0.15), (b"I", 0.05), (b"X", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4: visual mode I collapses selection and inserts at first non-whitespace
    (b"  echo hello", 0.05), (b"\x1b", 0.15), (b"v", 0.05), (b"gh", 0.05), (b"I", 0.05), (b"X", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
    # 5: default mode I on whitespace-only line inserts after leading whitespace
    (b"    ", 0.05), (b"\x1b", 0.15), (b"gh", 0.04), (b"I", 0.05), (b"X", 0.05), (b"\x07", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l ins_i_states (string match -r -a 'INS_I BUF=\[.*\] MODE=\[[a-z_]*\]' -- "$pty_I_out")
    assert_equal (count $ins_i_states) "5" "PTY I (insert_at_line_start): Captured all 5 checkpoints"
    if test (count $ins_i_states) -ge 5
        assert_equal "$ins_i_states[1]" 'INS_I BUF=[  Xecho hello] SEL=[] POS=[3] MODE=[insert]' "PTY: default I on indented line inserts at first non-whitespace"
        assert_equal "$ins_i_states[2]" 'INS_I BUF=[  Xecho hello] SEL=[] POS=[3] MODE=[insert]' "PTY: default I with selection collapses selection and inserts at first non-whitespace"
        assert_equal "$ins_i_states[3]" 'INS_I BUF=[Xecho hello] SEL=[] POS=[1] MODE=[insert]' "PTY: default I on unindented line inserts at col 0"
        assert_equal "$ins_i_states[4]" 'INS_I BUF=[  Xecho hello] SEL=[] POS=[3] MODE=[insert]' "PTY: visual I collapses selection and inserts at first non-whitespace"
        assert_equal "$ins_i_states[5]" 'INS_I BUF=[    X] SEL=[] POS=[5] MODE=[insert]' "PTY: default I on whitespace-only line inserts after leading whitespace"
    end
else
    echo "  SKIP: python3 not available for I PTY tests"
end

# ==============================================================================
# --- Testing Special Registers in __fish_helix_show_registers ---
# ==============================================================================
echo
echo "--- Testing Special Registers in __fish_helix_show_registers ---"

set -l test_show_special_regs (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    function fish_clipboard_paste; printf 'clip_val'; end
    function __fish_helix_get_register --argument-names reg
        if test \"\$reg\" = '*'
            printf 'primary_val'
            return
        end
    end
    __fish_helix_set_register '/' 'search_pat'
    commandline -r -- 'current_buf_cmd'
    __fish_helix_show_registers
" 2>&1 | string replace -r -a '\e(\[[0-9;]*[A-Za-z]|\(B)' '')
assert_contains "$test_show_special_regs" "* (primary)  : primary_val" "__fish_helix_show_registers displays primary selection (*) register"
assert_contains "$test_show_special_regs" "/ (search)   : search_pat" "__fish_helix_show_registers displays search (/) register"
assert_contains "$test_show_special_regs" "% (buffer)   : current_buf_cmd" "__fish_helix_show_registers displays buffer (%) register"

# ==============================================================================
# --- Testing Integer Increment / Decrement (Ctrl-a / Ctrl-x) ---
# ==============================================================================
echo
echo "--- Testing Integer Increment / Decrement (Ctrl-a / Ctrl-x) ---"

set -l bind_ca_vis (bind -M visual ctrl-a | string trim)
assert_contains "$bind_ca_vis" "__fish_helix_increment 1" "ctrl-a in visual mode increments integer"

set -l bind_cx_vis (bind -M visual ctrl-x | string trim)
assert_contains "$bind_cx_vis" "__fish_helix_increment -1" "ctrl-x in visual mode decrements integer"

if type -q python3
    set -l pty_inc_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

state_hook = r"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
for m in insert default visual
    bind -M $m ctrl-g '\''printf "\\nINC BUF=[%s] SEL=[%s] POS=[%s] MODE=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(string join "\\\\n" -- (commandline -s))" "$(commandline -C)" "$fish_bind_mode"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
fish_helix_key_bindings
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.05):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"P> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit("PTY INC prompt timeout")
buf = b""

steps = [
    # 1: Ctrl-a from start of line finds 8080 and increments to 8081 (cursor on last digit 1)
    (b"curl localhost:8080", 0.05), (b"\x1b", 0.08), (b"gh", 0.04), (b"\x01", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 2: 5 Ctrl-a on 10 -> 15
    (b"i", 0.04), (b"sleep 10", 0.05), (b"\x1b", 0.08), (b"5\x01", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: Ctrl-x fires immediately and decrements 10 -> 9 (cursor on 9)
    (b"i", 0.04), (b"sleep 10", 0.05), (b"\x1b", 0.08), (b"\x18", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4: 3 Ctrl-x on 1 -> -2
    (b"i", 0.04), (b"val=1", 0.05), (b"\x1b", 0.08), (b"3\x18", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 5: Ctrl-a on negative -5 -> -4
    (b"i", 0.04), (b"seq -5 5", 0.05), (b"\x1b", 0.08), (b"ghw\x01", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 6: Multiline isolation: Ctrl-a on line 1 with no number does not touch line 2
    (b"i", 0.04), (b"echo hi\x1b\rport=80", 0.05), (b"\x1b", 0.08), (b"gg\x01", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l inc_states (string match -r -a 'INC BUF=\[[^\]]*\] SEL=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\]' -- "$pty_inc_out")
    assert_equal (count $inc_states) "6" "PTY Inc/Dec: Captured all 6 checkpoints"
    if test (count $inc_states) -ge 6
        assert_equal "$inc_states[1]" 'INC BUF=[curl localhost:8081] SEL=[] POS=[18] MODE=[default]' "PTY: Ctrl-a finds integer forward on line and increments 8080 -> 8081"
        assert_equal "$inc_states[2]" 'INC BUF=[sleep 15] SEL=[] POS=[7] MODE=[default]' "PTY: 5 Ctrl-a increments 10 -> 15"
        assert_equal "$inc_states[3]" 'INC BUF=[sleep 9] SEL=[] POS=[6] MODE=[default]' "PTY: Ctrl-x fires immediately and decrements 10 -> 9"
        assert_equal "$inc_states[4]" 'INC BUF=[val=-2] SEL=[] POS=[5] MODE=[default]' "PTY: 3 Ctrl-x decrements 1 -> -2"
        assert_equal "$inc_states[5]" 'INC BUF=[seq -4 5] SEL=[] POS=[5] MODE=[default]' "PTY: Ctrl-a increments negative -5 -> -4"
        assert_equal "$inc_states[6]" 'INC BUF=[echo hi\nport=80] SEL=[] POS=[0] MODE=[default]' "PTY: Ctrl-a on line without number does not cross newline"
    end
else
    echo "  SKIP: python3 not available for Ctrl-a / Ctrl-x PTY tests"
end

echo
echo "--- Testing Multiline X / x / Alt-x / J Newline Bounds (PTY) ---"
if type -q python3
    set -l pty_ml_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

state_hook = r"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
for m in insert default visual
    bind -M $m ctrl-g '\''printf "\\nML BUF=[%s] POS=[%s] MODE=[%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(commandline -C)" "$fish_bind_mode"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.05):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"P> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit("PTY ML prompt timeout")
buf = b""

steps = [
    # 1: gg X d deletes line 1 including newline
    (b"echo (\x1b\rfoo bar\x1b\rbaz)", 0.05), (b"\x1b", 0.08), (b"ggXd", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 2: gg w X d deletes line 1 including newline
    (b"i", 0.04), (b"echo (\x1b\rfoo bar\x1b\rbaz)", 0.05), (b"\x1b", 0.08), (b"ggwXd", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: gg w x d deletes line 1 including newline
    (b"i", 0.04), (b"echo (\x1b\rfoo bar\x1b\rbaz)", 0.05), (b"\x1b", 0.08), (b"ggwxd", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4: gg x d deletes line 1 including newline
    (b"i", 0.04), (b"echo (\x1b\rfoo bar\x1b\rbaz)", 0.05), (b"\x1b", 0.08), (b"ggxd", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 5: gg j gh w w x d on line 2 deletes line 2 including newline
    (b"i", 0.04), (b"echo (\x1b\rfoo bar\x1b\rbaz)", 0.05), (b"\x1b", 0.08), (b"ggjghwwxd", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 6: gg x Alt-x d on line1\n\nline3 does not spill into empty line 2
    (b"i", 0.04), (b"line1\x1b\r\x1b\rline3", 0.05), (b"\x1b", 0.08), (b"ggx\x1bxd", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 7: gg x x J preserves newline before line 3
    (b"i", 0.04), (b"echo (\x1b\rfoo bar\x1b\rbaz)", 0.05), (b"\x1b", 0.08), (b"ggxxJ", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l ml_states (string match -r -a 'ML BUF=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\]' -- "$pty_ml_out")
    assert_equal (count $ml_states) "7" "PTY Multiline Bounds: Captured all 7 checkpoints"
    if test (count $ml_states) -ge 7
        assert_equal "$ml_states[1]" 'ML BUF=[foo bar\nbaz)] POS=[0] MODE=[default]' "PTY: gg X d deletes line 1 including newline"
        assert_equal "$ml_states[2]" 'ML BUF=[foo bar\nbaz)] POS=[0] MODE=[default]' "PTY: gg w X d deletes line 1 including newline"
        assert_equal "$ml_states[3]" 'ML BUF=[foo bar\nbaz)] POS=[0] MODE=[default]' "PTY: gg w x d deletes line 1 including newline"
        assert_equal "$ml_states[4]" 'ML BUF=[foo bar\nbaz)] POS=[0] MODE=[default]' "PTY: gg x d deletes line 1 including newline"
        assert_equal "$ml_states[5]" 'ML BUF=[echo (\nbaz)] POS=[7] MODE=[default]' "PTY: gg j gh w w x d deletes line 2 including newline"
        assert_equal "$ml_states[6]" 'ML BUF=[\nline3] POS=[0] MODE=[default]' "PTY: gg x Alt-x d does not spill into following empty line"
        assert_equal "$ml_states[7]" 'ML BUF=[echo ( foo bar\nbaz)] POS=[0] MODE=[default]' "PTY: gg x x J preserves newline before line 3"
    end
else
    echo "  SKIP: python3 not available for multiline newline bounds PTY tests"
end

echo
echo "--- Testing Paste (p / P) Selection & Follow-up Verbs (PTY) ---"
if type -q python3
    set -l pty_paste_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")

state_hook = r"""
function fish_prompt; echo -n "P> "; end
function fish_greeting; end
for m in insert default visual
    bind -M $m ctrl-g '\''set -l s (commandline --selection-start 2>/dev/null; or echo none); set -l e (commandline --selection-end 2>/dev/null; or echo none); printf "\nPASTE BUF=[%s] POS=[%s] MODE=[%s] SEL=[%s:%s]\n" "$(string join "\\\\n" -- (commandline -b))" "$(commandline -C)" "$fish_bind_mode" "$s" "$e"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.05):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"P> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit("PTY Paste prompt timeout")
buf = b""

steps = [
    # 1: p selects pasted range in default mode
    (b"hello", 0.05), (b"\x1b", 0.08), (b"ghwyp", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 2: p d deletes pasted text immediately
    (b"i", 0.04), (b"hello", 0.05), (b"\x1b", 0.08), (b"ghwypd", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: P selects pasted range in default mode
    (b"i", 0.04), (b"world", 0.05), (b"\x1b", 0.08), (b"ghwyghP", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4: p ; collapses selection to last pasted char
    (b"i", 0.04), (b"ab", 0.05), (b"\x1b", 0.08), (b"ghwyp;", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 5: p ms" surrounds pasted text
    (b"i", 0.04), (b"hi", 0.05), (b"\x1b", 0.08), (b"ghwypms\"", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 6: p > indents line with pasted text
    (b"i", 0.04), (b"a", 0.05), (b"\x1b", 0.08), (b"ghyp>", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 7: visual mode p returns to default mode with pasted char selected, and d deletes it
    (b"i", 0.04), (b"abc", 0.05), (b"\x1b", 0.08), (b"ghylvlpd", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 8: x y p on non-last line preserves trailing newline and pastes on a new line
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"ggxyp", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 9: x y P on non-last line preserves trailing newline and pastes above
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"ggxyP", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 10: up arrow after paste collapses selection in default mode
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"ggxyp\x1b[A", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
    # 11: down arrow with active selection collapses selection in default mode
    (b"i", 0.04), (b"line1\x1b\rline2", 0.05), (b"\x1b", 0.08), (b"ggx\x1b[B", 0.06), (b"\x07", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l paste_states (string match -r -a 'PASTE BUF=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\] SEL=\[[^\]]*\]' -- "$pty_paste_out")
    assert_equal (count $paste_states) "11" "PTY Paste: Captured all 11 checkpoints"
    if test (count $paste_states) -ge 11
        assert_equal "$paste_states[1]" 'PASTE BUF=[hellohello] POS=[9] MODE=[default] SEL=[5:10]' "PTY: p selects pasted range in default mode"
        assert_equal "$paste_states[2]" 'PASTE BUF=[hello] POS=[4] MODE=[default] SEL=[none:none]' "PTY: p d deletes pasted text immediately"
        assert_equal "$paste_states[3]" 'PASTE BUF=[worldworld] POS=[4] MODE=[default] SEL=[0:5]' "PTY: P selects pasted range in default mode"
        assert_equal "$paste_states[4]" 'PASTE BUF=[abab] POS=[3] MODE=[default] SEL=[none:none]' "PTY: p ; collapses selection to last pasted char"
        assert_equal "$paste_states[5]" 'PASTE BUF=[hi"hi"] POS=[2] MODE=[default] SEL=[none:none]' "PTY: p ms\" surrounds pasted text"
        assert_equal "$paste_states[6]" 'PASTE BUF=[    aa] POS=[5] MODE=[default] SEL=[5:6]' "PTY: p > indents line preserving pasted selection"
        assert_equal "$paste_states[7]" 'PASTE BUF=[abc] POS=[2] MODE=[default] SEL=[none:none]' "PTY: visual p returns to default mode with pasted text selected for d"
        assert_equal "$paste_states[8]" 'PASTE BUF=[line1\nline1\nline2] POS=[11] MODE=[default] SEL=[6:12]' "PTY: gg x y p preserves trailing newline and pastes on a new line"
        assert_equal "$paste_states[9]" 'PASTE BUF=[line1\nline1\nline2] POS=[5] MODE=[default] SEL=[0:6]' "PTY: gg x y P preserves trailing newline and pastes on a new line above"
        assert_equal "$paste_states[10]" 'PASTE BUF=[line1\nline1\nline2] POS=[5] MODE=[default] SEL=[none:none]' "PTY: up arrow after paste collapses selection in default mode"
        assert_equal "$paste_states[11]" 'PASTE BUF=[line1\nline2] POS=[10] MODE=[default] SEL=[none:none]' "PTY: down arrow with active selection collapses selection in default mode"
    end
else
    echo "  SKIP: python3 not available for paste selection PTY tests"
end

echo
echo "--- Testing Format (=) via fish_indent ---"

set -l bind_fmt_def (bind -M default = | string trim)
assert_contains "$bind_fmt_def" "__fish_helix_format" "= in default mode binds to __fish_helix_format"

set -l bind_fmt_vis (bind -M visual = | string trim)
assert_contains "$bind_fmt_vis" "__fish_helix_format" "= in visual mode binds to __fish_helix_format"

# Functional: format entire multiline buffer with no active selection
if command -q fish_indent
    set -l test_fmt_buf_out (fish -i --no-config -c "
        source $plugin_dir/functions/fish_helix_key_bindings.fish
        fish_helix_key_bindings default
        commandline -r (printf '%s\n%s\n%s' 'if true' 'echo   hi' 'end' | string collect)
        commandline -C 10
        __fish_helix_format
        printf 'FMT_RES=[%s]\n' (string join '\\n' -- (commandline -b))
    " 2>/dev/null | string collect)
    set -l test_fmt_buf (string match -r 'FMT_RES=\[([^\]]*)\]' -- "$test_fmt_buf_out")[2]
    assert_equal "$test_fmt_buf" 'if true\n    echo hi\nend' "= with no selection formats entire multiline buffer via fish_indent"
else
    echo "  SKIP: fish_indent not available for = format test"
end

# Functional: empty buffer is a no-op
set -l test_fmt_empty_out (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    fish_helix_key_bindings default
    commandline -r ''
    commandline -C 0
    __fish_helix_format
    printf 'FMT_RES=[%s|%s]\n' (string join '\\n' -- (commandline -b)) (commandline -C)
" 2>/dev/null | string collect)
set -l test_fmt_empty (string match -r 'FMT_RES=\[([^\]]*)\]' -- "$test_fmt_empty_out")[2]
assert_equal "$test_fmt_empty" "|0" "= on empty buffer is a no-op"

# Functional: already-formatted buffer is unchanged
set -l test_fmt_idem_out (fish -i --no-config -c "
    source $plugin_dir/functions/fish_helix_key_bindings.fish
    fish_helix_key_bindings default
    commandline -r (printf '%s\n%s\n%s' 'if true' '    echo hi' 'end' | string collect)
    commandline -C 8
    __fish_helix_format
    printf 'FMT_RES=[%s]\n' (string join '\\n' -- (commandline -b))
" 2>/dev/null | string collect)
set -l test_fmt_idem (string match -r 'FMT_RES=\[([^\]]*)\]' -- "$test_fmt_idem_out")[2]
assert_equal "$test_fmt_idem" 'if true\n    echo hi\nend' "= on already-formatted buffer leaves buffer unchanged"

if command -q python3; and command -q fish_indent
    set -l pty_fmt_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")
state_hook = """
function fish_prompt; echo -n "F> "; end
function fish_greeting; end
for m in insert default visual
    bind -M $m ctrl-g '\''set -l s (commandline --selection-start 2>/dev/null; or echo none); set -l e (commandline --selection-end 2>/dev/null; or echo none); printf "\\nFMT BUF=[%s] POS=[%s] MODE=[%s] SEL=[%s:%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(commandline -C)" "$fish_bind_mode" "$s" "$e"'\''
    bind -M $m ctrl-t '\''commandline -r (printf "%s\\n%s\\n%s" "if true" "echo   hi" "end" | string collect); commandline -C 0; set fish_bind_mode default; commandline -f end-selection repaint-mode'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings default
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.06):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"F> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit(1)

def wait_for_count(needle, target_count, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if buf.count(needle) >= target_count:
            return True
    return False

pre_steps = [
    # 1: = in default mode with no selection formats multiline buffer
    [(b"\x14", 0.08), (b"=", 0.25), (b"\x07", 0.08)],
    # 2: visual mode = formats selection and returns to default mode with formatted range selected
    [(b"iecho   a   b", 0.08), (b"\x1b", 0.15), (b"ghvgl=", 0.25), (b"\x07", 0.08)],
    # 3: x line selection + = formats only selected line and preserves trailing newline
    [(b"\x14", 0.08), (b"j", 0.08), (b"x", 0.08), (b"=", 0.25), (b"\x07", 0.08)],
]

for idx, group in enumerate(pre_steps, 1):
    for data, pause in group:
        send(data, pause)
    wait_for_count(b"FMT BUF=[", idx, timeout=8.0)
    send(b"\x03", 0.12)

send(b"iexit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l fmt_states (string match -r -a 'FMT BUF=\[[^\]]*\] POS=\[[^\]]*\] MODE=\[[^\]]*\] SEL=\[[^\]]*\]' -- "$pty_fmt_out")
    assert_equal (count $fmt_states) "3" "PTY Format (=): Captured all 3 checkpoints"
    if test (count $fmt_states) -ge 3
        assert_equal "$fmt_states[1]" 'FMT BUF=[if true\n    echo hi\nend] POS=[0] MODE=[default] SEL=[none:none]' "PTY: = formats multiline buffer via fish_indent"
        assert_equal "$fmt_states[2]" 'FMT BUF=[echo a b] POS=[7] MODE=[default] SEL=[0:8]' "PTY: visual = formats selection and returns to default mode with selection preserved"
        assert_equal "$fmt_states[3]" 'FMT BUF=[if true\necho hi\nend] POS=[15] MODE=[default] SEL=[8:16]' "PTY: x = formats only selected line preserving trailing newline and selection"
    end
else
    echo "  SKIP: python3 not available for format PTY tests"
end


# ------------------------------------------------------------------
# Shell-Aware Textobjects (mia/maa, mim/mam, mig/mag, mip/map)
# ------------------------------------------------------------------
echo
echo "--- Testing Shell-Aware Textobjects (mia/maa, mim/mam, mig/mag, mip/map) ---"

# Unit tests: __fish_helix_find_arg_bounds
set -l arg_cmd 'git commit --flag="hello world" \'single arg\' foo\\ bar (math 1 + 2)'
# Cursor inside "hello world" (at index 21 -> 'e')
set -l arg_in (__fish_helix_find_arg_bounds i "$arg_cmd" 21)
assert_equal "$arg_in[1]" "11" "find_arg_bounds inside --flag=\"hello world\" start"
assert_equal "$arg_in[2]" "31" "find_arg_bounds inside --flag=\"hello world\" end"
assert_equal (string sub -s (math "$arg_in[1] + 1") -l (math "$arg_in[2] - $arg_in[1]") -- "$arg_cmd") '--flag="hello world"' "find_arg_bounds extracts full --flag=\"hello world\""

set -l arg_ar (__fish_helix_find_arg_bounds a "$arg_cmd" 21)
assert_equal "$arg_ar[1]" "11" "find_arg_bounds around --flag=\"hello world\" start"
assert_equal "$arg_ar[2]" "32" "find_arg_bounds around --flag=\"hello world\" includes trailing space"

# Single-quoted arg
set -l arg_sq (__fish_helix_find_arg_bounds i "$arg_cmd" 36)
assert_equal (string sub -s (math "$arg_sq[1] + 1") -l (math "$arg_sq[2] - $arg_sq[1]") -- "$arg_cmd") "'single arg'" "find_arg_bounds selects full single-quoted arg"

# Escaped-space arg
set -l arg_esc (__fish_helix_find_arg_bounds i "$arg_cmd" 48)
assert_equal (string sub -s (math "$arg_esc[1] + 1") -l (math "$arg_esc[2] - $arg_esc[1]") -- "$arg_cmd") 'foo\\ bar' "find_arg_bounds selects escaped-space arg"

# Command substitution arg (at end of buffer -> around includes leading space)
set -l arg_sub_in (__fish_helix_find_arg_bounds i "$arg_cmd" 58)
assert_equal (string sub -s (math "$arg_sub_in[1] + 1") -l (math "$arg_sub_in[2] - $arg_sub_in[1]") -- "$arg_cmd") '(math 1 + 2)' "find_arg_bounds selects command substitution arg"
set -l arg_sub_ar (__fish_helix_find_arg_bounds a "$arg_cmd" 58)
assert_equal (string sub -s (math "$arg_sub_ar[1] + 1") -l (math "$arg_sub_ar[2] - $arg_sub_ar[1]") -- "$arg_cmd") ' (math 1 + 2)' "find_arg_bounds around last arg includes leading space"

# Cursor on whitespace jumps forward to next argument
set -l arg_ws (__fish_helix_find_arg_bounds i "echo   --flag=1" 5)
assert_equal (string sub -s (math "$arg_ws[1] + 1") -l (math "$arg_ws[2] - $arg_ws[1]") -- "echo   --flag=1") '--flag=1' "find_arg_bounds on whitespace jumps to next arg"

# Unit tests: __fish_helix_find_closest_pair
set -l cp_cmd 'echo "hello (world [1 2])"'
set -l cp_inner (__fish_helix_find_closest_pair "$cp_cmd" 19)
assert_equal "$cp_inner[1]" "19" "find_closest_pair on [1 2] selects ["
assert_equal "$cp_inner[2]" "23" "find_closest_pair on [1 2] selects ]"

set -l cp_mid (__fish_helix_find_closest_pair "$cp_cmd" 14)
assert_equal "$cp_mid[1]" "12" "find_closest_pair on world selects ("
assert_equal "$cp_mid[2]" "24" "find_closest_pair on world selects )"

set -l cp_outer (__fish_helix_find_closest_pair "$cp_cmd" 7)
assert_equal "$cp_outer[1]" "5" "find_closest_pair on hello selects opening quote"
assert_equal "$cp_outer[2]" "25" "find_closest_pair on hello selects closing quote"

# Unmatched paren inside quote should not break outer quote matching
set -l cp_unmatched (__fish_helix_find_closest_pair 'echo "(test"' 8)
assert_equal "$cp_unmatched[1]" "5" "find_closest_pair ignores unmatched ( inside quotes"
assert_equal "$cp_unmatched[2]" "11" "find_closest_pair matches closing quote"

# Unit tests: __fish_helix_find_buffer_bounds
set -l buf_multi (printf '\n  \necho a\necho b\n\n' | string collect -N)
set -l buf_in (__fish_helix_find_buffer_bounds i "$buf_multi")
assert_equal "$buf_in[1]" "4" "find_buffer_bounds inside trims leading blank lines"
assert_equal "$buf_in[2]" "16" "find_buffer_bounds inside trims trailing blank lines and newline"

set -l buf_ar (__fish_helix_find_buffer_bounds a "$buf_multi")
assert_equal "$buf_ar[1]" "0" "find_buffer_bounds around starts at 0"
assert_equal "$buf_ar[2]" "18" "find_buffer_bounds around includes entire buffer"

set -l buf_blank (__fish_helix_find_buffer_bounds i (printf '   \n\n  ' | string collect -N))
assert_equal (count $buf_blank) "0" "find_buffer_bounds inside all-blank buffer returns nothing"

# Unit tests: __fish_helix_find_paragraph_bounds
set -l para_buf (printf 'echo 1\necho 2\n\necho 3\n\n\necho 4' | string collect -N)
# Paragraph 1 (cursor at 0)
set -l p1_in (__fish_helix_find_paragraph_bounds i "$para_buf" 0)
assert_equal "$p1_in[1]" "0" "find_paragraph_bounds mip p1 start"
assert_equal "$p1_in[2]" "13" "find_paragraph_bounds mip p1 end (includes trailing newline)"

set -l p1_ar (__fish_helix_find_paragraph_bounds a "$para_buf" 0)
assert_equal "$p1_ar[1]" "0" "find_paragraph_bounds map p1 start"
assert_equal "$p1_ar[2]" "14" "find_paragraph_bounds map p1 end (includes blank separator line)"

# Last paragraph (cursor at 24 -> 'echo 4')
set -l p3_in (__fish_helix_find_paragraph_bounds i "$para_buf" 24)
assert_equal "$p3_in[1]" "24" "find_paragraph_bounds mip last paragraph start"
assert_equal "$p3_in[2]" "29" "find_paragraph_bounds mip last paragraph end"

set -l p3_ar (__fish_helix_find_paragraph_bounds a "$para_buf" 24)
assert_equal "$p3_ar[1]" "22" "find_paragraph_bounds map last paragraph includes leading blank lines"
assert_equal "$p3_ar[2]" "29" "find_paragraph_bounds map last paragraph end"

# PTY tests for mia/maa, mim/mam, mig/mag, mip/map
if command -q python3
    set -l pty_to_out (env PLUGIN_DIR="$plugin_dir" TERM=dumb python3 -c '
import fcntl, os, pty, select, subprocess, termios, time

plugin_dir = os.environ.get("PLUGIN_DIR")
state_hook = """
function fish_prompt; echo -n "F> "; end
function fish_greeting; end
for m in insert default visual
    bind -M $m ctrl-g '\''set -l s (commandline --selection-start 2>/dev/null; or echo none); set -l e (commandline --selection-end 2>/dev/null; or echo none); printf "\\nTO BUF=[%s] POS=[%s] MODE=[%s] SEL=[%s:%s]\\n" "$(string join "\\\\n" -- (commandline -b))" "$(commandline -C)" "$fish_bind_mode" "$s" "$e"'\''
end
"""

init_cmd = f"""
set -p fish_function_path {plugin_dir}/functions
set -g fish_escape_delay_ms 20
fish_helix_key_bindings default
{state_hook}
"""

master, slave = pty.openpty()
def setup_pty():
    os.setsid()
    fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

proc = subprocess.Popen(
    ["fish", "--no-config", "-i", "--init-command", init_cmd],
    stdin=slave, stdout=slave, stderr=slave,
    preexec_fn=setup_pty, close_fds=True,
)
os.close(slave)

buf = b""
def drain(timeout=0.12):
    global buf
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.02)
        if r:
            try:
                chunk = os.read(master, 4096)
                if not chunk:
                    break
                buf += chunk
            except OSError:
                break

def wait_for(needle, timeout=8.0):
    end = time.time() + timeout
    while time.time() < end:
        drain(0.04)
        if needle in buf:
            return True
    return False

def send(data, pause=0.06):
    os.write(master, data)
    time.sleep(pause)
    drain(0.04)

if not wait_for(b"F> "):
    os.close(master)
    proc.kill()
    proc.wait()
    raise SystemExit(1)

steps = [
    # 1: mia selects full --flag="hello world" argument
    (b"i", 0.04), (b"cmd --flag=\"hello world\" tail", 0.06), (b"\x1b", 0.08), (b"gh10lmia", 0.12), (b"\x07", 0.08), (b"\x03", 0.06),
    # 2: maa d deletes --flag="hello world" and trailing space cleanly
    (b"i", 0.04), (b"cmd --flag=\"hello world\" tail", 0.06), (b"\x1b", 0.08), (b"gh10lmaad", 0.12), (b"\x07", 0.08), (b"\x03", 0.06),
    # 3: mim selects inside closest enclosing pair [1 2]
    (b"i", 0.04), (b"echo \"a (b [1 2])\"", 0.06), (b"\x1b", 0.08), (b"gh13lmim", 0.12), (b"\x07", 0.08), (b"\x03", 0.06),
    # 4: mam selects around closest enclosing pair [1 2]
    (b"i", 0.04), (b"echo \"a (b [1 2])\"", 0.06), (b"\x1b", 0.08), (b"gh13lmam", 0.12), (b"\x07", 0.08), (b"\x03", 0.06),
    # 5: mig trims leading/trailing blank lines on multiline buffer
    (b"i", 0.04), (b"\x1b\recho hi\x1b\r", 0.06), (b"\x1b", 0.08), (b"mig", 0.12), (b"\x07", 0.08), (b"\x03", 0.06),
    # 6: mag selects entire multiline buffer including blank lines
    (b"i", 0.04), (b"\x1b\recho hi\x1b\r", 0.06), (b"\x1b", 0.08), (b"mag", 0.12), (b"\x07", 0.08), (b"\x03", 0.06),
    # 7: mip d deletes first paragraph leaving blank line
    (b"i", 0.04), (b"echo 1\x1b\r\x1b\recho 2", 0.06), (b"\x1b", 0.08), (b"ggmipd", 0.12), (b"\x07", 0.08), (b"\x03", 0.06),
    # 8: map d deletes first paragraph and trailing blank line
    (b"i", 0.04), (b"echo 1\x1b\r\x1b\recho 2", 0.06), (b"\x1b", 0.08), (b"ggmapd", 0.12), (b"\x07", 0.08), (b"\x03", 0.06),
    # 9: visual mode mia preserves visual mode
    (b"i", 0.04), (b"cmd \"a b\" tail", 0.06), (b"\x1b", 0.08), (b"gh5lvmia", 0.12), (b"\x07", 0.08), (b"\x03", 0.06),
]

for data, pause in steps:
    send(data, pause)

send(b"exit\n", 0.15)
drain(0.2)
os.close(master)
try:
    proc.wait(timeout=2)
except subprocess.TimeoutExpired:
    proc.kill()
    proc.wait()

print(buf.decode("utf-8", errors="replace").replace("\r\n", "\n"))
' 2>&1 | string collect)

    set -l to_states (string match -r -a 'TO BUF=\[.*?\] POS=\[[^\]]*\] MODE=\[[^\]]*\] SEL=\[[^\]]*\]' -- "$pty_to_out")
    assert_equal (count $to_states) "9" "PTY Textobjects: Captured all 9 checkpoints"
    if test (count $to_states) -ge 9
        assert_equal "$to_states[1]" 'TO BUF=[cmd --flag="hello world" tail] POS=[23] MODE=[default] SEL=[4:24]' "PTY: mia selects full --flag=\"hello world\""
        assert_equal "$to_states[2]" 'TO BUF=[cmd tail] POS=[4] MODE=[default] SEL=[none:none]' "PTY: maa d deletes --flag=\"hello world\" and trailing space"
        assert_equal "$to_states[3]" 'TO BUF=[echo "a (b [1 2])"] POS=[14] MODE=[default] SEL=[12:15]' "PTY: mim selects inside closest enclosing [1 2]"
        assert_equal "$to_states[4]" 'TO BUF=[echo "a (b [1 2])"] POS=[15] MODE=[default] SEL=[11:16]' "PTY: mam selects around closest enclosing [1 2]"
        assert_equal "$to_states[5]" 'TO BUF=[\necho hi\n] POS=[7] MODE=[default] SEL=[1:8]' "PTY: mig trims leading/trailing blank lines"
        assert_equal "$to_states[6]" 'TO BUF=[\necho hi\n] POS=[7] MODE=[default] SEL=[0:8]' "PTY: mag selects entire multiline buffer"
        assert_equal "$to_states[7]" 'TO BUF=[\necho 2] POS=[0] MODE=[default] SEL=[none:none]' "PTY: mip d deletes first paragraph leaving blank line"
        assert_equal "$to_states[8]" 'TO BUF=[echo 2] POS=[0] MODE=[default] SEL=[none:none]' "PTY: map d deletes first paragraph and blank separator"
        assert_equal "$to_states[9]" 'TO BUF=[cmd "a b" tail] POS=[8] MODE=[visual] SEL=[4:9]' "PTY: visual mia preserves visual mode and selects arg"
    end
else
    echo "  SKIP: python3 not available for textobject PTY tests"
end


echo
echo "================================================="
echo "Results: $passed Passed, $failed Failed"
echo "================================================="

if test $failed -gt 0
    exit 1
else
    exit 0
end
