#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/../lib/backup.sh"

timestamp=$(date +"%Y%m%d_%H%M%S")
mise_config_folder="${XDG_CONFIG_HOME:-$HOME/.config}/mise"
mise_config_file="$mise_config_folder/config.toml"
backup_dir="$SCRIPT_DIR/backups/${timestamp}"

brew bundle install --file="$SCRIPT_DIR/brewfile" --verbose

backup_file "$mise_config_file" "$backup_dir/mise.toml"

mkdir -p "$mise_config_folder"
echo "Updating mise config ${mise_config_file}"
cp "$SCRIPT_DIR/mise.toml" "$mise_config_file"

mise install --yes

prune_backups "$SCRIPT_DIR/backups"
