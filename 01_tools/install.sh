#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

timestamp=$(date +"%Y%m%d_%H%M%S")
mise_config_folder="${XDG_CONFIG_HOME:-$HOME/.config}/mise"
mise_config_file="$mise_config_folder/config.toml"
backup_dir="$SCRIPT_DIR/backups/${timestamp}"

brew bundle install --file="$SCRIPT_DIR/brewfile" --verbose

if [ -f "$mise_config_file" ]; then
	mkdir -p "$backup_dir"
	echo "Creating backup of ${mise_config_file} in ${backup_dir}"
	cp -p "$mise_config_file" "$backup_dir/mise.toml"
fi

mkdir -p "$mise_config_folder"
echo "Updating mise config ${mise_config_file}"
cp "$SCRIPT_DIR/mise.toml" "$mise_config_file"

mise install --yes
