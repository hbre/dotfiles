# Key bindings. Sourced from ~/.zshrc.

bindkey -e

# Keys: Up/Down search the history for the text before the cursor, Shift-Tab goes back in the menu
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[Z' reverse-menu-complete

# Word-wise: Ctrl/Alt-Left/Right jump, Ctrl-Backspace (sends ^H) and Ctrl-Delete delete
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word
bindkey '^H' backward-kill-word
bindkey '^[[3;5~' kill-word
bindkey '^[[3~' delete-char
