# Changelog

All notable changes to **T68k-fish-helix** are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Shell-aware and structural textobjects in `functions/__fish_helix_textobject.fish`: `mia`/`maa` (`__fish_helix_find_arg_bounds`) for full Fish shell arguments (respecting quotes, escapes, and nested command substitutions), `mim`/`mam` (`__fish_helix_find_closest_pair`) for the closest enclosing bracket or quote pair, `mip`/`map` (`__fish_helix_find_paragraph_bounds`) for paragraphs, and `mig`/`mag` (`__fish_helix_find_buffer_bounds`) for trimmed/full buffer selection, documented in `README.md` and `__fish_helix_cheatsheet`.
- New `__fish_helix_format` helper (`functions/__fish_helix_format.fish`) bound to `=` in Normal (`default`) and Select (`visual`) modes to format the active selection (preserving trailing newlines and updated selection bounds) or the entire command buffer via `fish_indent` and return to `default` mode, documented in `README.md`.

## [0.2.1] - 2026-12-14

### Fixed

- Fixed `X` (`__fish_helix_extend_to_line_bounds`) and partial-line `x` (`__fish_helix_select_line`) on multiline buffers to include the trailing newline on non-last lines (so a following `d` removes the whole line instead of leaving an empty line), and updated `is_full_lines` in `exclusive` mode to recognize full lines including their trailing newline.
- Fixed `Alt+x` (`__fish_helix_shrink_to_line_bounds`) not to spill into a following empty line after a newline-terminated selection, to require the trailing newline on non-last lines, and to clamp the end cursor accurately on the last line.
- Fixed `J` / `Alt+J` (`__fish_helix_join_lines`) on multiline selections ending with a newline (e.g. `gg x x J`) so the trailing newline separating the selection from the following line is preserved.
- Fixed `up` (`__fish_helix_up`) and `down` cursor keys in Normal (`default`) mode to collapse any active selection (`end-selection`) and clear `__fish_helix_count`, matching `left`/`right`/`home`/`end` and `h`/`j`/`k`/`l`.
- Fixed `p` (`__fish_helix_paste_after`) and `P` (`__fish_helix_paste_before`) in `functions/__fish_helix_paste.fish` to select the pasted span in `default` mode (via shared `__fish_helix_paste_apply`) so follow-up verbs (`d`, `>`, `ms"`, `;`) act immediately on the pasted text, and to use `string collect -N` when reading registers so trailing newlines (such as `x` `y` `p` on a non-last line) are preserved.

## [0.2.0] - 2026-12-13

### Added

- New `__fish_helix_increment` helper (`functions/__fish_helix_increment.fish`) bound to `Ctrl-a` (increment) and `Ctrl-x` (decrement) in Normal (`default`) and Select (`visual`) modes with repeat count support, scoping `Ctrl-x Ctrl-e` to `insert` mode so `Ctrl-x` executes immediately (`<space>e` remains available in Normal and Select modes).
- Extracted `functions/__fish_helix_motions.fish` and `functions/__fish_helix_history.fish` so every Helix helper lives in a single modular file under `functions/`.
- New `__fish_helix_case` helper (`functions/__fish_helix_case.fish`) for selection-aware `~`, `` ` ``, and ``Alt+` `` case conversions in Normal and Visual modes.
- New `__fish_helix_match_bracket` helper (`functions/__fish_helix_match_bracket.fish`) supporting `<>` and quote pairs (`"`, `'`, `` ` ``) for `mm` and `gm` in addition to `jump-to-matching-bracket`.
- New `__fish_helix_substr` helper (`functions/__fish_helix_substr.fish`) to slice Fish strings while preserving internal and trailing newlines.
- New `__fish_helix_goto_line_end` helper (`functions/__fish_helix_goto_line_end.fish`) to move to the end of the current line without invoking Fish's `end-of-line` widget.
- New `helix_jump` minor mode and jump helpers (`functions/__fish_helix_jump.fish`) supporting `f`, `F`, `t`, `T`, `Alt+.`, and `Alt+,` with repeat counts, regex/UTF-8 safety, and underscore cursor styling in `fish_helix_cursor`.

### Changed

- Updated `__fish_helix_show_registers` (`<space>"`) to also display the primary selection (`*`), search (`/`), and buffer (`%`) registers when non-empty.
- Eliminated all 42 duplicated inline helper definitions from `functions/fish_helix_key_bindings.fish` (shrinking it from 2,898 lines / ~109 KB to 453 lines / ~28.3 KB) by loading `functions/__fish_helix_*.fish` and `functions/fish_helix_cursor.fish` cleanly via `status current-filename`.
- Modernized `r<char>` (`replace_one` / `helix_replace_one`), `"` register selection (`helix_register` / `helix_register_visual`), and `m`-mode textobjects/surround (`helix_textobject_inside`, `helix_textobject_around`, `helix_surround_add`, `helix_surround_delete`, `helix_surround_replace_old`, `helix_surround_replace_new`) to use Fish 4.5+ `'' get-key` wildcard minor-mode bindings (requiring Fish Shell 4.5+ alongside `forward-word-end`), reducing total preset/active bindings from 2,075 to 458 and unlocking UTF-8 `r<char>` replacement plus arbitrary surround delimiters (`ms*`, `mr*=`, etc.).
- Updated `f`, `F`, `t`, `T`, `Alt+.`, and `Alt+,` in Normal (`default`) mode to create selections from cursor to/till the target character, and updated `f<Enter>`/`t<Enter>`/`F<Enter>`/`T<Enter>` in Normal mode to stay in `default` mode.
- Updated `v` in Normal mode to preserve any existing active selection when entering `visual` mode.
- Aligned `p` (`__fish_helix_paste_after`) and `P` (`__fish_helix_paste_before`) with Helix semantics by pasting after or before an active selection without replacing it (leaving replacement to `R`), routed `<space>p` and `<space>P` in both `default` and `visual` modes through them using register `+`, and replaced the queuing-bugged `forward-char yank` fallback with `$fish_killring[1]`.
- Made `y` (`__fish_helix_yank`) non-mutating by reading the selection or character directly instead of running `kill-selection yank`, preserving undo history and Fish's kill-ring.

### Fixed

- Fixed `_t68k_fish_helix_uninstall` (`conf.d/t68k_fish_helix.fish`) to erase all global and universal `__fish_helix_*` and `fish_helix_*` state/configuration variables (including dynamic register variables) on uninstall.
- Fixed `I` (`insert_at_line_start`) in both Normal (`default`) and Select (`visual`) modes to move to the first non-whitespace character via `__fish_helix_goto_first_nonwhitespace` instead of column 0 (`beginning-of-line`), matching Helix and the cheatsheet.
- Fixed `f`, `F`, `t`, `T`, `Alt+.`, and `Alt+,` destroying existing selections or leaving stray 1-character selections when the target character is not found or canceled; routed them through the `helix_jump` `get-key` minor mode (`__fish_helix_prepare_jump`, `__fish_helix_execute_jump`, `__fish_helix_repeat_jump`) with repeat count support (`2fx`), direction-reversed `Alt+,` repeats, and regex/UTF-8 character matching.
- Fixed `gl`, `end`, and `f`/`t`+`<Enter>` triggering Fish's `end-of-line` autosuggestion acceptance and mutating the buffer by using [`__fish_helix_goto_line_end`](functions/__fish_helix_goto_line_end.fish) directly via `commandline -C`.
- Fixed multiline and sub-line indentation selection bounds in [`__fish_helix_indent`](functions/__fish_helix_indent.fish) and [`__fish_helix_unindent`](functions/__fish_helix_indent.fish) by converting exclusive `--selection-end` offsets to inclusive bounds, shifting mid-line selection starts on indent, replacing `forward-char` loops with `commandline -C`, and clamping empty-buffer and line-start unindent cursors accurately.
- Fixed `e` and `E` in both Normal (`__fish_helix_normal_e`, `__fish_helix_normal_E`) and Select/Visual (`__fish_helix_visual_e`, `__fish_helix_visual_E`) modes by replacing Fish's `forward-word-end` / `forward-bigword-end` with [`__fish_helix_step_word_end`](functions/__fish_helix_motions.fish) so stepping from the last character of a word selects from the next character to the end of the next word, treats `_` as a word character, separates punctuation runs cleanly on `e` vs `E`, and matches Helix across counts and trailing whitespace.
- Aligned Normal-mode `w`/`W` (`__fish_helix_normal_w`, `__fish_helix_normal_W`) and `b`/`B` (`__fish_helix_normal_b`, `__fish_helix_normal_B`) with Helix by stepping from the cursor position rather than selection bounds, keeping whitespace under the cursor when moving backward with `b`/`B`, and preserving the active selection when already at buffer start (`cursor <= 0`).
- Kept the active selection when exiting Select (`visual`) mode with `Esc`, `Ctrl-[`, or `v`, when pressing `Esc`/`Ctrl-[` in Normal (`default`) mode, and when yanking with `y` or `<space>y`; aligned `i`/`a`/`I`/`A`/`o`/`O` insert transitions to collapse selections to their start/end bounds in both `default` and `visual` modes, restored `visual` mode when cancelling `r`, and added `gt`/`gb` to `visual` mode.
- Preserved Normal (`default`) and Select (`visual`) modes across selection and editing commands to match Helix (`x`, `X`, `Alt+x`, `%`, `mi`/`ma` preserve the active mode; `>`/`<` return to `default`; `;`, `J`, and `Alt+J` in `visual` mode stay in `visual`).
- Guarded `__fish_helix_delete` (`d`) and `__fish_helix_change` (`c`) on empty buffers (or past-end positions) so they do not clobber default, named, or clipboard registers.
- Collapsed active Normal (`default`) mode selections before moving on Goto commands (`gh`, `gl`, `gs` via `__fish_helix_goto_first_nonwhitespace`, `gg`, `ge`, `gt`, `gb`) and navigation keys (`left`, `right`, `home`, `end`), while preserving selection extension in `visual` mode.
- Preserved internal and boundary newlines across multiline register/clipboard operations (`p`, `P`, `R`, `<space>R`), count-repeated pastes (`2p`), character replacement (`r`), selection extraction (`y`, `d`, `c`, `ms`), and buffer slicing (`__fish_helix_substr` + `| string collect`) so newlines are never flattened into spaces or dropped at line boundaries.
- Preserved pending repeat counts across `"` (`__fish_helix_select_register`) so `3"cp` repeats paste 3 times interactively.
- Guarded empty and multi-character `$fish_key` inputs (arrows, `<Backspace>`, `<Delete>`, `<Enter>`) in `__fish_helix_execute_replace`, `__fish_helix_handle_register_key`, and `__fish_helix_match_dispatch`, and restored `__fish_helix_prev_mode` on cancelled or unmatched `ms`/`md`/`mr`/`mi`/`ma` commands so minor modes never stick.
- Added underscore cursor styling in `fish_helix_cursor` for `helix_surround_*` and `helix_textobject_*` minor modes.
- Fixed 1-character word selection in `__fish_helix_normal_w`/`W` and `__fish_helix_visual_w`/`W` (e.g. `"a b c"`) so consecutive single-character words select cleanly.
- Cleared lingering `__fish_helix_count` numeric prefixes across uncounted commands, motions, and edits so stale counts do not leak into subsequent motions.
- Bound `enter`, `ctrl-j`, `ctrl-m`, and `ctrl-enter` (`-m insert`, `end-selection execute`) in `default` and `visual` modes, and updated `ctrl-c` in both modes to reset repeat count, register, and selection state cleanly.
- Fixed forward-selection deletion and change in `__fish_helix_delete_noyank` (and routed `*` primary-register `d`/`c` through it) to replace the buffer atomically via `commandline -r` and preserve insert-mode cursor positioning without `inclusive` EOF clamping.
- Rewrote `ms<char>` (`__fish_helix_surround_add`) to resolve word bounds directly and replace atomically via `commandline -r`, and fixed newline preservation in `md<char>` and `mr<old><new>`.
- Fixed `X` (`__fish_helix_extend_to_line_bounds`) for multiline forward and backward selections by computing line offsets directly from the buffer.
- Fixed multiline `commandline -b` / `commandline -s` list-flattening bugs across word motions, line bounds, indentation, textobjects, trim, replace, surround, clipboard replace, and the `%` register by capturing with double-quoted command substitution (`"$(...)"`).
- Replaced `seq`-based cursor-stepping loops with `while` loops so zero-length steps behave reliably when `seq 0` emits `1 0` (e.g. stock macOS `/usr/bin/seq`).
- Fixed `__fish_helix_atuin_search` fallback when `atuin` is unavailable to switch to insert mode and invoke `commandline -f history-pager repaint-mode`.
- Fixed `or`/`and` precedence in `fish_helix_cursor` so pre-existing `fish_cursor_replace_one` settings are preserved.
- Fixed `__fish_helix_show_registers` interpreting backslash escapes inside register values by printing with `printf '%s\n'` instead of `printf '%b'`.
- Fixed handler and prompt cleanup in `__fish_helix_key_bindings_remove_handlers` (erasing `__fish_helix_cursor*` helpers/handlers) and `_t68k_fish_helix_uninstall` (restoring `__fish_helix_original_mode_prompt` to `fish_mode_prompt`).

## [0.1.0] - 2026-10-20

### Added

- Core Helix selection-first modal keybindings (`fish_helix_key_bindings`) supporting Normal (`default`), Insert (`insert`), Select (`visual`), and Replace (`replace_one`) modes, plus `t68k_fish_helix_enable` / `t68k_fish_helix_disable` and Fisher/OMF plugin lifecycle hooks (`conf.d/t68k_fish_helix.fish`).
- Dynamic terminal cursor styling (`fish_helix_cursor`) and standalone modal prompt badge (`fish_helix_mode_prompt`) with auto-detection for Tide, Starship, and Hydro.
- Custom selection-oriented word/BIGWORD motions (`w`, `b`, `e`, `W`, `B`, `E`), character jump motions (`f`, `F`, `t`, `T`, `Alt+.`, `Alt+,`, and `<Enter>` line-bound jumps), Goto navigation (`gh`, `gl`, `gs`, `gg`, `ge`, `gt`, `gb`, `gp`, `gm`), and numeric repeat count prefixes (`1`–`9`, `0`).
- Selection and multiline editing commands: line selection and bounds (`x`, `X`, `Alt+x`), buffer select (`%`), selection collapse/flip/trim/direction (`;`, `Alt+;`, `_`, `Alt+:`), line joining (`J`, `Alt+J`), indentation (`>`, `<`), single-char/selection replace (`r<char>`), case conversions (`~`, `` ` ``, ``Alt+` ``), undo/redo (`u`, `U`), and line comment toggling (`#`, `<space>c`).
- Match & surround operations (`mm`, `ms`, `md`, `mr`) and textobject selections (`mi`, `ma` for quotes, brackets/aliases `b`/`r`/`B`, and `w`/`W`).
- Full Helix register support (`"a`–`"z`, `"A`–`"Z`, `"0`–`"9`, `"+`, `"*`, `"_`, `""`, `"/`, `":`, `"%`) with `<space>"` register inspector, register-aware `d`/`c`/`y`/`p`/`P`/`R`, and `<space>` system clipboard/editor/completion bindings (`<space>y`, `<space>p`, `<space>R`, `<space>e`, `<space>f`, `Ctrl-x Ctrl-e`).
- History search (`/`, `?`, `Ctrl-r`, `<space>b`, `n`, `N`) with configurable Atuin integration (`fish_helix_atuin`, `fish_helix_atuin_up`) and native `history-pager` fallback.
- Interactive keybindings cheatsheet (`<space>?`, `<space>h`) and automated unit/regression test suite (`tests/test_helix_bindings.fish`).

[Unreleased]: https://github.com/Toshi68k/t68k-fish-helix/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/Toshi68k/t68k-fish-helix/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/Toshi68k/t68k-fish-helix/commits/v0.1.0
