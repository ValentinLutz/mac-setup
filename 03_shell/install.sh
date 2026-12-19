#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

timestamp=$(date +"%Y%m%d_%H%M%S")
backup_dir="$SCRIPT_DIR/backups/${timestamp}"
bash_profile_file="$HOME/.bash_profile"
bashrc_file="$HOME/.bashrc"
inputrc_file="$HOME/.inputrc"

tmp_shells=""
cleanup() {
	if [ -n "$tmp_shells" ]; then
		rm -f "$tmp_shells"
	fi
}
trap cleanup EXIT

backup_file() {
	local source_file=$1
	local backup_name=$2

	if [ -f "$source_file" ]; then
		mkdir -p "$backup_dir"
		echo "Creating backup of ${source_file} in ${backup_dir}"
		cp -p "$source_file" "$backup_dir/$backup_name"
	fi
}

brew bundle install --file="$SCRIPT_DIR/brewfile" --verbose

homebrew_prefix="$(brew --prefix)"
bash_path="${homebrew_prefix}/bin/bash"
if [ ! -x "$bash_path" ]; then
	echo "Error: Homebrew bash not found at ${bash_path}." >&2
	exit 1
fi

backup_file "$bash_profile_file" ".bash_profile"
echo "Updating bash profile ${bash_profile_file}"
cp "$SCRIPT_DIR/.bash_profile" "${bash_profile_file}"

backup_file "$bashrc_file" ".bashrc"
echo "Updating bash config ${bashrc_file}"
cp "$SCRIPT_DIR/.bashrc" "${bashrc_file}"

backup_file "$inputrc_file" ".inputrc"
echo "Updating readline config ${inputrc_file}"
cp "$SCRIPT_DIR/.inputrc" "${inputrc_file}"

if [ "$(uname -s)" = "Darwin" ]; then
	if ! grep -Fxq -- "$bash_path" /etc/shells; then
		echo "Adding ${bash_path} to /etc/shells (requires sudo)"
		tmp_shells=$(mktemp)
		cp /etc/shells "$tmp_shells"
		if [ -s "$tmp_shells" ] && [ -n "$(tail -c 1 "$tmp_shells")" ]; then
			printf '\n' >>"$tmp_shells"
		fi
		printf '%s\n' "$bash_path" >>"$tmp_shells"
		sudo install -m 644 -o root -g wheel "$tmp_shells" /etc/shells
	fi

	current_user=$(id -un)
	current_shell=$(dscl . -read "/Users/${current_user}" UserShell | awk '{print $2}')
	if [ "$current_shell" != "$bash_path" ]; then
		echo "Setting default login shell to ${bash_path} (requires sudo)"
		sudo chsh -s "$bash_path" "$current_user"
	else
		echo "Default login shell is already ${bash_path}"
	fi
fi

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

echo "Shell configuration updated. Log out and back in for GUI apps and agents to inherit the new default login shell."
