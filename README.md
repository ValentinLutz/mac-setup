# mac-setup

Automated macOS development environment setup and configuration. This repository provides installation and configuration scripts for essential development tools and shell environments.

## Overview

This project is organized into modular configuration sections, each handling a specific tool or environment. You can run all modules or selectively install specific ones.

### Modules

| Module | Purpose |
|--------|---------|
| **01_tools** | Installs development tools via Homebrew and mise |
| **02_ghostty** | Configures Ghostty terminal emulator with custom settings |
| **03_shell** | Sets Homebrew Bash as the default shell with Starship, completion, and history search |
| **04_docker** | Installs and configures Docker for containerization |
| **05_git** | Configures Git with custom settings and commit hooks |
| **06_ssh** | SSH key setup and configuration for secure connections |
| **07_aws** | AWS CLI SSO profile configuration |
| **08_agents** | Deploys the shared agent instruction file and skills to Claude Code, Codex, opencode, pi, and Antigravity |
| **09_macos** | Configures macOS defaults (Keyboard, Finder, Dock, Screenshots) and enables Touch ID for `sudo` |

## Pre-requisites

1. **Homebrew** - Required for installing packages
   - Install from [brew.sh](https://brew.sh/)
   - Or run: `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"`

2. **Xcode Command Line Tools** - Required by Homebrew
   - Install via: `xcode-select --install`

## Installation

### Option 1: Install All Modules

Run each module target in the recommended order:

```bash
make tools
make ghostty
make shell
make docker
make git
make ssh
make aws
make agents
make macos
```

### Option 2: Install Specific Module

Run the matching target (see `make help` for the full list):

```bash
make shell
```

## Module Details

### 01_tools
Installs apps and shell utilities via Homebrew from `brewfile`, and versioned CLI tools, language runtimes, and build tools via mise from `mise.toml`.

**What it does:**
- Installs everything in `01_tools/brewfile`, including mise itself
- Backs up `~/.config/mise/config.toml` and replaces it with `mise.toml`
- Runs `mise install` for every tool in `mise.toml`

To pin a tool to an older version, change its entry in `mise.toml` (for example `agy = "1.5.29"`) and run `make tools` again. Edits made with `mise use --global` only change the local copy and are overwritten on the next run.

### 02_ghostty
Installs the Ghostty terminal and applies the provided configuration (`config`) to `~/.config/ghostty/config`. Ghostty inherits the user's default macOS login shell (Homebrew Bash). An existing configuration is backed up first.

### 03_shell
Sets Homebrew Bash as the default macOS login shell and configures interactive Bash with Starship, `bash-completion@2`, `fzf`, `zoxide`, and readline history search.

**What it does:**
- Installs Homebrew Bash, `bash-completion@2`, and Starship
- Backs up existing `~/.bash_profile`, `~/.bashrc`, and `~/.inputrc` with a timestamp
- Installs custom `.bash_profile`, `.bashrc`, and `.inputrc` configurations
- Registers Homebrew Bash in `/etc/shells` and sets it as the default login shell with `sudo chsh` (log out and back in for GUI apps and agents to inherit the new default shell)

### 04_docker
Installs the Docker CLI, Colima, and supporting container tools. The installer backs up any existing `~/.docker/config.json` and merges `docker.config.json` into it (preserving the active Docker context and logged-in registry keys while clearing any plaintext auth tokens), storing registry credentials in the macOS Keychain via `docker-credential-osxkeychain` and adding the Homebrew CLI plugin directory. Run `docker login <registry>` again after installation if migrating from plaintext credentials into the Keychain.

It also backs up and replaces `~/.colima/_templates/default.yaml` with `colima.yaml`, which Colima applies to every new instance.

**Configuration files:** `docker.config.json`, `colima.yaml`

Docker requires a Linux virtual machine on macOS. Start it once after installation:

```bash
colima start
docker info
```

Colima registers a `colima` Docker context and points the CLI at it, so `docker`, `docker compose`, and `docker buildx` work without further setup. For later sessions, start the stopped VM with `colima start` and shut it down with `colima stop`.

### 05_git
Configures Git with custom global settings and local repository hooks.

**What it does:**
- Backs up existing `~/.gitconfig` and `~/.gitconfigs/`
- Installs global Git configuration
- Registers `05_git/.gitconfigs/default/hooks/commit-msg` as a config-based hook (requires Git 2.54 or newer), so it runs alongside each repo's own hooks
- Applies directory-based identity: repos under `~/Projects/monkescience/` and `~/Projects/valentinlutz/` get their own `user` config, everything else under `~/Projects/` uses the default. Core settings and hooks are shared from the default config

### 06_ssh
Provides instructions for SSH key setup and configuration.

**Steps:**
1. Create SSH keys (see `06_ssh/README.md`)
2. Add the key to GitHub
3. Run `make ssh` to configure SSH client settings

The installed SSH configuration includes `~/.ssh/config.d/*.conf` for machine-local hosts, scopes the GitHub key to `github.com`, adds it to the SSH agent, and stores its passphrase in the macOS Keychain.

### 07_aws
Configures AWS CLI SSO profiles for the dev, prod, and root accounts.

**What it does:**
- Backs up existing `~/.aws/config`
- Installs AWS SSO config for explicit dev, prod, and root profiles
- Enables `aws sso login --profile dev`, `aws sso login --profile prod`, and `aws sso login --profile root`

### 08_agents
Deploys a single shared agent instruction file and common skills to multiple coding agents.

**What it does:**
- Copies `AGENTS.md` verbatim to Claude Code, Codex, opencode, pi, and Antigravity
- Honors `CLAUDE_CONFIG_DIR`, `CODEX_HOME`, `XDG_CONFIG_HOME`, and `PI_CODING_AGENT_DIR`, with each agent's standard user directory as the fallback, plus `~/.gemini` for Antigravity
- Installs Claude Code `settings.json`, opencode `opencode.json`, and Codex `config.toml`
- Installs shared skills globally for Claude Code, opencode, pi, Codex, and Antigravity (set `AGENTS_SKILLS_SOURCE_DIR` to install skills from a local directory instead of the remote repositories)

### 09_macos
Applies macOS defaults and enables Touch ID authentication for `sudo`.

**What it does:**
- Enables Dark Mode and disables wallpaper tinting in windows
- Configures faster keyboard repeat, disables smart substitutions and auto-correct, enables full keyboard dialog navigation (leaving press-and-hold untouched), and swaps Control and Command on the built-in Apple Silicon keyboard (`0-0-0`)
- Enables trackpad tap to click and linear mouse tracking (`scaling = 0.6875`)
- Expands save and print dialogs by default
- Configures Finder to show hidden files, all file extensions, path bar, and status bar, default to list view, search the current folder, sort folders first, disable the file extension change warning, auto-remove Trash items after 30 days, and avoid writing `.DS_Store` files on network and USB volumes
- Auto-hides the Dock, sets icon size to `48`, uses the `scale` minimize effect, hides recent apps, groups windows by app in Mission Control, stops Spaces from rearranging or switching on app activation, and removes tiled window margins
- Saves PNG screenshots to `~/Downloads`
- Enables Touch ID for `sudo` via `/etc/pam.d/sudo_local` (prompts for `sudo` once if not already configured, and backs up any existing `sudo_local` file)
- Restarts Finder, Dock, and SystemUIServer (log out and back in for keyboard changes to take effect)

## Backups

Installation scripts create timestamped backups before overwriting existing configuration files. Backups are stored in a `backups/` folder next to each install script, for example `03_shell/backups/<timestamp>/`. Each install script keeps the 5 newest backups and prunes older ones. These folders are gitignored, so backups stay local and are never committed.

## Customization

Each module contains configuration files that you can customize before installation:

- `01_tools/brewfile` - Homebrew apps and shell utilities
- `01_tools/mise.toml` - Global mise tools and their versions
- `02_ghostty/config` - Ghostty terminal configuration
- `03_shell/.bash_profile` - Bash login profile (sources `~/.bashrc`)
- `03_shell/.bashrc` - Bash environment, PATH, completion, fzf, zoxide, and Starship configuration
- `03_shell/.inputrc` - Readline completion and Up/Down history prefix search configuration
- `04_docker/docker.config.json` - Base Docker CLI configuration
- `04_docker/colima.yaml` - Colima VM template applied to new instances
- `05_git/.gitconfig` - Git global configuration and per-directory identity rules
- `05_git/.gitconfigs/default/` - Default identity, Git hooks, and shared core settings
- `05_git/.gitconfigs/monkescience/` and `05_git/.gitconfigs/valentinlutz/` - Per-directory identity overrides for repos under `~/Projects/monkescience/` and `~/Projects/valentinlutz/`
- `06_ssh/config` - SSH client configuration
- `07_aws/config` - AWS CLI SSO profile configuration
- `08_agents/AGENTS.md` - Shared agent instructions deployed to Claude Code, Codex, opencode, pi, and Antigravity
- `09_macos/install.sh` - macOS defaults and Touch ID for `sudo` configuration

## Troubleshooting

### Homebrew Installation Fails
- Ensure Xcode Command Line Tools are installed: `xcode-select --install`
- Check internet connection
- Run `brew doctor` to diagnose issues

### Bash Configuration Doesn't Load
- Manually reload: `source ~/.bashrc`
- Check your login shell: `dscl . -read "/Users/$(id -un)" UserShell`

### Git Hooks Not Working
- Ensure hooks are executable: `chmod +x ~/.gitconfigs/default/hooks/*`
- Check that Git is 2.54 or newer: `git --version`
- List active hooks from inside a repo under `~/Projects/`: `git hook list commit-msg`
