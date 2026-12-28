# zsh/conf.d/fzf.zsh

# fzf environment, sourcing of its key bindings and completion, and the
# custom directory picker binding.
#
# FZF_TMUX is disabled so popups render inline in the current pane instead
# of a tmux popup.
#
# See: https://github.com/junegunn/fzf/blob/master/shell/key-bindings.zsh
# See: conf.d/git-widgets.zsh (fzf usage inside git pickers)

(( $+commands[fzf] )) || return 0

# Disable tmux popup, force inline rendering in the current pane
export FZF_TMUX=0

export FZF_DEFAULT_OPTS="
--height=20%
--preview='bat --color=always --style=numbers --line-range=:500 {} 2>/dev/null || cat {}'
--preview-window=wrap,hidden,border-sharp
--bind=ctrl-l:toggle-preview
--bind=ctrl-f:preview-down
--bind=ctrl-b:preview-up
"

export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'

# File and directory previews
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:500 {} 2>/dev/null || cat {}'"
export FZF_ALT_C_OPTS="--preview 'eza -1 --color=always {} 2>/dev/null || ls -1A {}'"

# Load fzf key bindings and completion (requires fzf >= 0.48)
source <(fzf --zsh)

# Use Ctrl+F for directory selection and disable the default Alt+C
for _keymap in viins vicmd; do
    bindkey -M $_keymap '^F' fzf-cd-widget
    bindkey -M $_keymap -r '^[c'
done
unset _keymap
