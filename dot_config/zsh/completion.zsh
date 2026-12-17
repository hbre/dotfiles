# Completion with built-in zsh features only. Sourced from ~/.zshrc.

# --- Completion: built-in zsh features only ---
# Completion scripts of installed tools are generated once into a cache dir (refreshed when the
# binary is newer), so gh, glab, chezmoi, uv, rg complete without any plugin.
typeset -g _zcomp_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/completions"
typeset -g _zcomp_regen=""
[[ -d $_zcomp_dir ]] || mkdir -p "$_zcomp_dir"
fpath=("$_zcomp_dir" $fpath)
[[ -d $HOME/.docker/completions ]] && fpath=("$HOME/.docker/completions" $fpath)
# Own completions from this repo (7z, ...), always there on every host
_zown="${XDG_CONFIG_HOME:-$HOME/.config}/zsh/completions"
[[ -d $_zown ]] && fpath=("$_zown" $fpath)
unset _zown

# _gen_completion <command> <generator command...>
_gen_completion() {
  local name=$1; shift
  local bin=${commands[$name]:-}
  [[ -n $bin ]] || return 0
  local file="$_zcomp_dir/_$name"
  if [[ ! -s $file || $bin -nt $file ]]; then
    if "$@" > "$file.tmp" 2>/dev/null && [[ -s "$file.tmp" ]]; then
      mv -f "$file.tmp" "$file" && _zcomp_regen=1
    else
      rm -f "$file.tmp"
    fi
  fi
}
_gen_completion gh gh completion -s zsh
_gen_completion glab glab completion -s zsh
_gen_completion chezmoi chezmoi completion zsh
_gen_completion uv uv generate-shell-completion zsh
_gen_completion rg rg --generate complete-zsh

# Full compinit once a day, or when a new completion script appeared, or when an fpath dir
# changed since the last dump (brew installs its completions later). Otherwise skip the
# security scan (-C), which makes shell start noticeably faster.
autoload -Uz compinit
() {
  setopt local_options extended_glob
  local dump="${XDG_CACHE_HOME:-$HOME/.cache}/zcompdump" d stale=""
  for d in $fpath; do
    [[ -d $d && $d -nt $dump ]] && { stale=1; break; }
  done
  if [[ -z $_zcomp_regen && -z $stale && -n $dump(#qN.mh-24) ]]; then
    compinit -C -d "$dump"
  else
    compinit -d "$dump"
  fi
}

# dotnet has no zsh script, it completes through "dotnet complete"
if (( $+commands[dotnet] )); then
  _dotnet_zsh_complete() {
    local completions=("$(dotnet complete "$words")")
    reply=( "${(ps:\n:)completions}" )
  }
  compctl -K _dotnet_zsh_complete dotnet
fi

setopt COMPLETE_IN_WORD ALWAYS_TO_END   # complete in the middle of a word, cursor to the end after
: ${LS_COLORS:='di=1;36:ln=35:ex=32'}   # macOS has none; used to colour completion lists

# Matching: case-insensitive, then partial words (foo-bar from fb), then one typo (_approximate)
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' completer _extensions _complete _approximate
zstyle ':completion:*:approximate:*' max-errors 1 numeric
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"
# Grouped results with headings, hints instead of silence
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{141}── %d ──%f'
zstyle ':completion:*:messages' format '%F{244}%d%f'
zstyle ':completion:*:warnings' format '%F{203}no matches for %d%f'
zstyle ':completion:*' verbose yes
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' special-dirs true             # offer . and .. for cd
zstyle ':completion:*:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*:*:git:*' tag-order 'common-commands all-commands'
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=38;5;203'
zstyle ':completion:*:*:*:*:processes' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'
