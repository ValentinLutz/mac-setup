#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/../lib/backup.sh"

timestamp=$(date +"%Y%m%d_%H%M%S")

aws_config_folder="$HOME/.aws"
aws_config_file="$aws_config_folder/config"
backup_dir="$SCRIPT_DIR/backups/${timestamp}"

mkdir -p "${aws_config_folder}"
chmod 700 "${aws_config_folder}"

backup_file "$aws_config_file" "$backup_dir/config"

echo "Updating aws config ${aws_config_file}"
cp "$SCRIPT_DIR/config" "${aws_config_file}"
chmod 600 "${aws_config_file}"

prune_backups "$SCRIPT_DIR/backups"
