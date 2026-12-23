# shellcheck shell=bash

backup_file() {
	local source_file=$1
	local backup_path=$2
	local target_dir

	[ -f "$source_file" ] || return 0
	target_dir=$(dirname "$backup_path")
	mkdir -p "$target_dir"
	echo "Creating backup of ${source_file} in ${target_dir}"
	cp -p "$source_file" "$backup_path"
}

prune_backups() {
	local backups_root=$1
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
