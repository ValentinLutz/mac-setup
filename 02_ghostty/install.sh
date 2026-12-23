#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/../lib/backup.sh"

timestamp=$(date +"%Y%m%d_%H%M%S")
ghostty_config_folder="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty"
ghostty_config_file="$ghostty_config_folder/config"
backup_dir="$SCRIPT_DIR/backups/${timestamp}"

brew bundle install --file="$SCRIPT_DIR/brewfile" --verbose

backup_file "$ghostty_config_file" "$backup_dir/config"

mkdir -p "$ghostty_config_folder"
echo "Updating ghostty config ${ghostty_config_file}"
cp "$SCRIPT_DIR/config" "$ghostty_config_file"

prune_backups "$SCRIPT_DIR/backups"
