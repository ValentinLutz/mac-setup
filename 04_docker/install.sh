#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

timestamp=$(date +"%Y%m%d_%H%M%S")
docker_config_folder="$HOME/.docker"
docker_config_file="$docker_config_folder/config.json"
colima_template_folder="$HOME/.colima/_templates"
colima_template_file="$colima_template_folder/default.yaml"
backup_dir="$SCRIPT_DIR/backups/${timestamp}"

brew bundle install --file="$SCRIPT_DIR/brewfile" --verbose

if [ -f "$docker_config_file" ]; then
	mkdir -p "$backup_dir"
	echo "Creating backup of ${docker_config_file} in ${backup_dir}"
	cp -p "$docker_config_file" "$backup_dir/config.json"
fi

mkdir -p "$docker_config_folder"
echo "Updating docker config ${docker_config_file}"
if [ -f "$docker_config_file" ]; then
	tmp_docker_config=$(mktemp "${docker_config_folder}/config.json.XXXXXX")
	trap 'rm -f "${tmp_docker_config:-}"' EXIT
	jq -s '
		(.[0] // {}) as $cur |
		.[1] as $base |
		$base
		| .auths = (($cur.auths // {}) | with_entries(.value = {}))
		| if ($cur.currentContext? != null) then .currentContext = $cur.currentContext else . end
	' "$docker_config_file" "$SCRIPT_DIR/docker.config.json" > "$tmp_docker_config"
	mv "$tmp_docker_config" "$docker_config_file"
else
	cp "$SCRIPT_DIR/docker.config.json" "$docker_config_file"
fi

if [ -f "$colima_template_file" ]; then
	mkdir -p "$backup_dir"
	echo "Creating backup of ${colima_template_file} in ${backup_dir}"
	cp -p "$colima_template_file" "$backup_dir/colima.yaml"
fi

mkdir -p "$colima_template_folder"
echo "Updating colima template ${colima_template_file}"
cp "$SCRIPT_DIR/colima.yaml" "$colima_template_file"

prune_backups() {
	local backups_root="$SCRIPT_DIR/backups"
	local keep=5
	local count=0
	local entry

	[ -d "$backups_root" ] || return 0
	while IFS= read -r entry; do
		count=$((count + 1))
		if [ "$count" -gt "$keep" ]; then
			rm -rf "$entry"
		fi
	done < <(find "$backups_root" -mindepth 1 -maxdepth 1 -type d -name '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]_[0-9][0-9][0-9][0-9][0-9][0-9]' | LC_ALL=C sort -r)
}

prune_backups
