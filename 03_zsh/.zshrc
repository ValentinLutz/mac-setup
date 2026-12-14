typeset -U path fpath

# Path to oh-my-zsh installation
export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"

# Homebrew configuration
export HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS=1
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)

plugins=(git)

source "$ZSH/oh-my-zsh.sh"

# History configuration
setopt HIST_IGNORE_SPACE

source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

# mise configuration
eval "$(mise activate zsh)"

# Go configuration
path+=("${GOPATH:-$HOME/go}/bin")

# Python configuration
path+=("$HOME/.local/bin")

# fzf configuration
source <(fzf --zsh)

# zoxide configuration
eval "$(zoxide init zsh)"

source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
