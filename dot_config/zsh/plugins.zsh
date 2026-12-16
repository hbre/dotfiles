# Optional plugins from the package manager. Sourced from ~/.zshrc.

# Autosuggestions (grey ghost text from history), only if installed, personal machines only
for _f in /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
          /home/linuxbrew/.linuxbrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
          /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
          /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh; do
  if [[ -r $_f ]]; then
    ZSH_AUTOSUGGEST_STRATEGY=(history completion)
    source "$_f"
    break
  fi
done
unset _f

# Syntax highlighting from the package manager, must be sourced last of the plugins
for _f in /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
          /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
          /home/linuxbrew/.linuxbrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
          /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  if [[ -r $_f ]]; then
    source "$_f"
    break
  fi
done
unset _f
