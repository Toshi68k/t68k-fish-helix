# History & Atuin integration helpers for Helix keybindings

function __fish_helix_is_atuin_enabled --description 'Check if Atuin integration is enabled and available'
    # 1. Explicit user disable
    if test "$fish_helix_atuin" = false
        return 1
    end

    # 2. Explicit user enable
    if test "$fish_helix_atuin" = true
        if functions -q _atuin_search; or type -q atuin
            return 0
        end
        return 1
    end

    # 3. Auto mode (default when unset or set to 'auto')
    if functions -q _atuin_search; or type -q atuin
        return 0
    end

    return 1
end

function __fish_helix_atuin_search --description 'Helix-aware wrapper for Atuin search'
    # Auto-initialize Atuin on demand if installed but not yet sourced
    if not functions -q _atuin_search
        if type -q atuin
            atuin init fish | source
        end
    end

    if functions -q _atuin_search
        # Temporarily spoof fish_vi_key_bindings so Atuin selects vim-normal or vim-insert
        set -l orig_bindings $fish_key_bindings
        set -g fish_key_bindings fish_vi_key_bindings
        _atuin_search $argv
        set -g fish_key_bindings $orig_bindings
    else
        set fish_bind_mode insert
        commandline -f history-pager repaint-mode
    end
end

function __fish_helix_history_search --description 'History search dispatcher (Helix /, ?, Space-b, Ctrl-r)'
    set -g __fish_helix_count
    if __fish_helix_is_atuin_enabled
        __fish_helix_atuin_search $argv
    else
        set fish_bind_mode insert
        commandline -f history-pager repaint-mode
    end
end

function __fish_helix_up --description 'Up arrow dispatcher (respects fish_helix_atuin_up)'
    set -g __fish_helix_count
    if test "$fish_bind_mode" = default
        commandline -f end-selection
    end
    if test "$fish_helix_atuin_up" = true; and __fish_helix_is_atuin_enabled
        if not functions -q _atuin_bind_up; and type -q atuin
            atuin init fish | source
        end
        if functions -q _atuin_bind_up
            _atuin_bind_up
            return
        end
    end

    if functions -q up-or-search
        up-or-search
    else
        commandline -f up-line
    end
    if test "$fish_bind_mode" = default
        commandline -f repaint-mode
    end
end
