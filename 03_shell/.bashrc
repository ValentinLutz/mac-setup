export HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS=1
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

_add_path() {
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="${PATH:+$PATH:}$1" ;;
  esac
}

_add_path "${GOPATH:-$HOME/go}/bin"
_add_path "$HOME/.local/bin"
if [ -d "$HOME/Library/Application Support/JetBrains/Toolbox/scripts" ]; then
  _add_path "$HOME/Library/Application Support/JetBrains/Toolbox/scripts"
fi
unset -f _add_path

if [[ $- == *i* ]]; then
  HISTCONTROL=ignoreboth:erasedups
  HISTSIZE=10000
  HISTFILESIZE=20000
  shopt -s histappend checkwinsize
  if (( BASH_VERSINFO[0] >= 4 )); then
    shopt -s globstar autocd
  fi

  if [[ ";${PROMPT_COMMAND:-};${STARSHIP_PROMPT_COMMAND:-};" != *";history -a;"* ]]; then
    PROMPT_COMMAND="${PROMPT_COMMAND:+${PROMPT_COMMAND};}history -a"
  fi

  if [[ -n "${HOMEBREW_PREFIX:-}" && -r "$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh" ]]; then
    # shellcheck source=/dev/null
    source "$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh"
  fi

  if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate bash)"
  fi

  if command -v fzf >/dev/null 2>&1; then
    eval "$(fzf --bash)"
  fi

  if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init bash)"
  fi

  if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
  fi
else
  _mise_shims="${MISE_DATA_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/mise}/shims"
  if [ -d "$_mise_shims" ]; then
    while [[ ":$PATH:" == *":$_mise_shims:"* ]]; do
      PATH=":$PATH:"
      PATH="${PATH//":$_mise_shims:"/:}"
      PATH="${PATH#:}"
      PATH="${PATH%:}"
    done
    PATH="$_mise_shims${PATH:+:$PATH}"
  fi
  unset _mise_shims
fi
export PATH
