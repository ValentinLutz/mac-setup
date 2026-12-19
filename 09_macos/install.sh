#!/bin/bash
set -euo pipefail

if [ "$(uname -s)" != "Darwin" ]; then
	echo "Error: 09_macos/install.sh only supports macOS." >&2
	exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
timestamp=$(date +"%Y%m%d_%H%M%S")
backup_dir="$SCRIPT_DIR/backups/${timestamp}"

tmp_sudo_local=""
cleanup() {
	if [ -n "$tmp_sudo_local" ]; then
		rm -f "$tmp_sudo_local"
	fi
}
trap cleanup EXIT

configure_appearance() {
	echo "Configuring appearance defaults"
	defaults delete NSGlobalDomain AppleInterfaceStyleSwitchesAutomatically >/dev/null 2>&1 || true
	defaults write NSGlobalDomain AppleInterfaceStyle -string "Dark"
	defaults write NSGlobalDomain AppleReduceDesktopTinting -bool true
}

configure_keyboard() {
	local left_ctrl=30064771296
	local left_cmd=30064771299
	local right_ctrl=30064771300
	local right_cmd=30064771303

	echo "Configuring keyboard and typing defaults"
	defaults write NSGlobalDomain KeyRepeat -int 2
	defaults write NSGlobalDomain InitialKeyRepeat -int 15
	defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
	defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
	defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
	defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false
	defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
	defaults write NSGlobalDomain AppleKeyboardUIMode -int 2
	defaults -currentHost write NSGlobalDomain com.apple.keyboard.modifiermapping.0-0-0 -array \
		"<dict><key>HIDKeyboardModifierMappingSrc</key><integer>${left_ctrl}</integer><key>HIDKeyboardModifierMappingDst</key><integer>${left_cmd}</integer></dict>" \
		"<dict><key>HIDKeyboardModifierMappingSrc</key><integer>${left_cmd}</integer><key>HIDKeyboardModifierMappingDst</key><integer>${left_ctrl}</integer></dict>" \
		"<dict><key>HIDKeyboardModifierMappingSrc</key><integer>${right_ctrl}</integer><key>HIDKeyboardModifierMappingDst</key><integer>${right_cmd}</integer></dict>" \
		"<dict><key>HIDKeyboardModifierMappingSrc</key><integer>${right_cmd}</integer><key>HIDKeyboardModifierMappingDst</key><integer>${right_ctrl}</integer></dict>"
}

configure_trackpad_and_mouse() {
	echo "Configuring trackpad and mouse defaults"
	defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
	defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
	defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
	defaults write NSGlobalDomain com.apple.mouse.linear -bool true
	defaults write NSGlobalDomain com.apple.mouse.scaling -float 0.6875
}

configure_dialogs() {
	echo "Configuring save and print dialog defaults"
	defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
	defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
	defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
	defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true
}

configure_finder() {
	echo "Configuring Finder defaults"
	defaults write NSGlobalDomain AppleShowAllExtensions -bool true
	defaults write com.apple.finder AppleShowAllFiles -bool true
	defaults write com.apple.finder ShowPathbar -bool true
	defaults write com.apple.finder ShowStatusBar -bool true
	defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
	defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
	defaults write com.apple.finder _FXSortFoldersFirst -bool true
	defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
	defaults write com.apple.finder FXRemoveOldTrashItems -bool true
	defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
	defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true
}

configure_dock() {
	echo "Configuring Dock and Spaces defaults"
	defaults write com.apple.dock tilesize -int 48
	defaults write com.apple.dock autohide -bool true
	defaults write com.apple.dock mineffect -string "scale"
	defaults write com.apple.dock show-recents -bool false
	defaults write com.apple.dock mru-spaces -bool false
	defaults write com.apple.dock expose-group-apps -bool true
	defaults write NSGlobalDomain AppleSpacesSwitchOnActivate -bool false
	defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false
}

configure_screenshots() {
	echo "Configuring screenshot defaults"
	mkdir -p "$HOME/Downloads"
	defaults write com.apple.screencapture location -string "$HOME/Downloads"
	defaults write com.apple.screencapture type -string "png"
}

configure_sudo_touch_id() {
	local sudo_local_file="/etc/pam.d/sudo_local"
	local sudo_local_template="/etc/pam.d/sudo_local.template"
	local pam_tid_regex='^[[:space:]]*auth[[:space:]]+sufficient[[:space:]]+pam_tid\.so([[:space:]]|$)'

	if [ -f "$sudo_local_file" ] && grep -Eq "$pam_tid_regex" "$sudo_local_file"; then
		echo "Touch ID for sudo is already enabled in ${sudo_local_file}"
		return
	fi

	tmp_sudo_local=$(mktemp)

	if [ -f "$sudo_local_file" ]; then
		mkdir -p "$backup_dir"
		echo "Creating backup of ${sudo_local_file} in ${backup_dir}"
		cp -p "$sudo_local_file" "$backup_dir/sudo_local"
		sed -E 's/^[[:space:]]*#[[:space:]]*(auth[[:space:]]+sufficient[[:space:]]+pam_tid\.so([[:space:]].*)?)$/\1/' "$sudo_local_file" >"$tmp_sudo_local"
		if ! grep -Eq "$pam_tid_regex" "$tmp_sudo_local"; then
			printf '\nauth       sufficient     pam_tid.so\n' >>"$tmp_sudo_local"
		fi
	elif [ -f "$sudo_local_template" ]; then
		sed -E 's/^[[:space:]]*#[[:space:]]*(auth[[:space:]]+sufficient[[:space:]]+pam_tid\.so([[:space:]].*)?)$/\1/' "$sudo_local_template" >"$tmp_sudo_local"
		if ! grep -Eq "$pam_tid_regex" "$tmp_sudo_local"; then
			printf '\nauth       sufficient     pam_tid.so\n' >>"$tmp_sudo_local"
		fi
	else
		printf 'auth       sufficient     pam_tid.so\n' >"$tmp_sudo_local"
	fi

	echo "Enabling Touch ID for sudo in ${sudo_local_file} (requires sudo)"
	sudo install -m 444 -o root -g wheel "$tmp_sudo_local" "$sudo_local_file"
}

restart_ui_services() {
	echo "Restarting Finder, Dock, and SystemUIServer"
	for app in Finder Dock SystemUIServer; do
		killall "$app" >/dev/null 2>&1 || true
	done
}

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

configure_appearance
configure_keyboard
configure_trackpad_and_mouse
configure_dialogs
configure_finder
configure_dock
configure_screenshots
configure_sudo_touch_id
prune_backups
restart_ui_services

echo "macOS settings applied. Log out and back in for keyboard changes to take effect."
