.PHONY: help tools ghostty shell docker git ssh aws agents macos

help:
	@echo "Usage: make <target>"
	@echo ""
	@echo "Targets:"
	@echo "  tools      Install Homebrew packages and mise tools"
	@echo "  ghostty    Configure Ghostty terminal"
	@echo "  shell      Configure Bash with Starship and completions"
	@echo "  docker     Configure Docker"
	@echo "  git        Configure Git"
	@echo "  ssh        Configure SSH"
	@echo "  aws        Configure AWS SSO"
	@echo "  agents     Install shared agent config and skills"
	@echo "  macos      Configure macOS settings and Touch ID for sudo"

tools:
	bash 01_tools/install.sh

ghostty:
	bash 02_ghostty/install.sh

shell:
	bash 03_shell/install.sh

docker:
	bash 04_docker/install.sh

git:
	bash 05_git/install.sh

ssh:
	bash 06_ssh/install.sh

aws:
	bash 07_aws/install.sh

agents:
	bash 08_agents/install.sh

macos:
	bash 09_macos/install.sh
