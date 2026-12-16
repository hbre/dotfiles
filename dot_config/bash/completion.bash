# Completion: bash-completion, generated scripts, readline settings. Sourced from ~/.bashrc.

# --- Completion: bash-completion from the package manager, no other plugin ---
if ! declare -F _init_completion >/dev/null 2>&1 && ! shopt -oq posix; then
  for _f in /usr/share/bash-completion/bash_completion \
            /etc/bash_completion \
            "${HOMEBREW_PREFIX:-/nonexistent}/etc/profile.d/bash_completion.sh" \
            /opt/homebrew/etc/profile.d/bash_completion.sh; do
    if [[ -r $_f ]]; then
      source "$_f"
      break
    fi
  done
  unset _f
fi

# Completion scripts of installed tools are generated once into a cache dir (refreshed when the
# binary is newer), so gh, glab, chezmoi, uv, rg complete without any plugin.
_bcomp_dir="${XDG_CACHE_HOME:-$HOME/.cache}/bash/completions"
[[ -d $_bcomp_dir ]] || mkdir -p "$_bcomp_dir"

# _gen_completion <command> <generator command...>
_gen_completion() {
  local name=$1; shift
  local bin file="$_bcomp_dir/$name.bash"
  bin=$(command -v "$name") || return 0
  if [[ ! -s $file || $bin -nt $file ]]; then
    if "$@" > "$file.tmp" 2>/dev/null && [[ -s "$file.tmp" ]]; then
      mv -f "$file.tmp" "$file"
    else
      rm -f "$file.tmp"
    fi
  fi
}
_gen_completion gh gh completion -s bash
_gen_completion glab glab completion -s bash
_gen_completion chezmoi chezmoi completion bash
_gen_completion uv uv generate-shell-completion bash
_gen_completion rg rg --generate complete-bash

for _f in "$_bcomp_dir"/*.bash; do
  [[ -r $_f ]] && source "$_f"
done
unset _f

# dotnet has no bash script, it completes through "dotnet complete"
if command -v dotnet >/dev/null 2>&1; then
  _dotnet_bash_complete() {
    local word=${COMP_WORDS[COMP_CWORD]} completions
    completions=$(dotnet complete --position "${COMP_POINT}" "${COMP_LINE}" 2>/dev/null)
    COMPREPLY=( $(compgen -W "$completions" -- "$word") )
  }
  complete -f -F _dotnet_bash_complete dotnet
fi

# Readline: matching case-insensitive, - and _ interchangeable, menu on Tab, grouped stats
bind 'set completion-ignore-case on'   # m:{a-zA-Z}={A-Za-z}
bind 'set completion-map-case on'      # foo-bar matches foo_bar
bind 'set show-all-if-ambiguous on'
bind 'set mark-symlinked-directories on'
bind 'set visible-stats on'
bind 'set colored-stats on'
bind 'set colored-completion-prefix on'
bind 'set page-completions off'
bind '"\t": menu-complete'            # menu select: Tab cycles through the matches
bind '"\e[Z": menu-complete-backward' # Shift-Tab goes back in the menu

# LS_COLORS: used by readline for colored completion lists (macOS has none)
export LS_COLORS="${LS_COLORS:-di=1;36:ln=35:ex=32}"
