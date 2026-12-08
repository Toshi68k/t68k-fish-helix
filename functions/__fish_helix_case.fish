function __fish_helix_case --argument-names action --description 'Helix: convert case of selection or char under cursor'
    set -g __fish_helix_count
    if commandline --selection-start >/dev/null 2>&1
        commandline -f $action end-selection repaint-mode
    else
        commandline -f begin-selection $action end-selection repaint-mode
    end
    set fish_bind_mode default
end
