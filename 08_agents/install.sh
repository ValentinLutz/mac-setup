#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

timestamp=$(date +"%Y%m%d_%H%M%S")
backup_dir="$SCRIPT_DIR/backups/${timestamp}"
opencode_home="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
claude_home="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
pi_home="${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}"
codex_home="${CODEX_HOME:-$HOME/.codex}"
antigravity_home="$HOME/.gemini"

skills_source_dir=""
if [ -n "${AGENTS_SKILLS_SOURCE_DIR:-}" ]; then
	if [ ! -d "$AGENTS_SKILLS_SOURCE_DIR" ]; then
		echo "Error: AGENTS_SKILLS_SOURCE_DIR is not an existing directory: ${AGENTS_SKILLS_SOURCE_DIR}" >&2
		exit 1
	fi
	skills_source_dir="$(cd -- "$AGENTS_SKILLS_SOURCE_DIR" && pwd)"
fi

mkdir -p "$opencode_home" "$claude_home" "$pi_home" "$codex_home" "$antigravity_home"

backup_file() {
	local source_file=$1
	local backup_name=$2

	if [ -f "$source_file" ]; then
		mkdir -p "$backup_dir"
		echo "Creating backup of ${source_file} in ${backup_dir}"
		cp -p "$source_file" "$backup_dir/$backup_name"
	fi
}

# Update opencode AGENTS.md
opencode_agents_file="$opencode_home/AGENTS.md"
backup_file "$opencode_agents_file" "opencode.AGENTS.md"
echo "Updating ${opencode_agents_file}"
cp "$SCRIPT_DIR/AGENTS.md" "${opencode_agents_file}"

# Update opencode.json
opencode_config_file="$opencode_home/opencode.json"
backup_file "$opencode_config_file" "opencode.json"
echo "Updating ${opencode_config_file}"
cp "$SCRIPT_DIR/opencode/opencode.json" "${opencode_config_file}"

# Update Claude Code CLAUDE.md
claude_md_file="$claude_home/CLAUDE.md"
backup_file "$claude_md_file" "claude.CLAUDE.md"
echo "Updating ${claude_md_file}"
cp "$SCRIPT_DIR/AGENTS.md" "${claude_md_file}"

# Update Claude Code settings.json
claude_settings_file="$claude_home/settings.json"
backup_file "$claude_settings_file" "claude.settings.json"
echo "Updating ${claude_settings_file}"
cp "$SCRIPT_DIR/claude/settings.json" "${claude_settings_file}"

# Update pi AGENTS.md
pi_agents_file="$pi_home/AGENTS.md"
backup_file "$pi_agents_file" "pi.AGENTS.md"
echo "Updating ${pi_agents_file}"
cp "$SCRIPT_DIR/AGENTS.md" "${pi_agents_file}"

# Update Codex AGENTS.md
codex_agents_file="$codex_home/AGENTS.md"
backup_file "$codex_agents_file" "codex.AGENTS.md"
echo "Updating ${codex_agents_file}"
cp "$SCRIPT_DIR/AGENTS.md" "${codex_agents_file}"

codex_config_file="$codex_home/config.toml"
backup_file "$codex_config_file" "codex.config.toml"
echo "Updating ${codex_config_file}"
cp "$SCRIPT_DIR/codex/config.toml" "${codex_config_file}"

# Update Antigravity GEMINI.md
antigravity_gemini_file="$antigravity_home/GEMINI.md"
backup_file "$antigravity_gemini_file" "antigravity.GEMINI.md"
echo "Updating ${antigravity_gemini_file}"
cp "$SCRIPT_DIR/AGENTS.md" "${antigravity_gemini_file}"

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

# Install shared skills globally for supported agents.
skills_cmd=(mise exec -- npx -y skills@1.9.0)
skills_agent_args=(-g -a claude-code -a opencode -a pi -a codex -a antigravity -y)

"${skills_cmd[@]}" remove --all -g
if [ -n "$skills_source_dir" ]; then
	"${skills_cmd[@]}" add "$skills_source_dir" --skill '*' "${skills_agent_args[@]}"
else
	"${skills_cmd[@]}" add anthropics/skills#main --skill skill-creator "${skills_agent_args[@]}"
	"${skills_cmd[@]}" add monkescience/skills#main "${skills_agent_args[@]}"
fi

prune_backups
