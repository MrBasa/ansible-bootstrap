#!/usr/bin/env bash
# Bootstrap script to prepare a Linux system for ansible-pull with MrBasa/ansible-bootstrap.
set -euo pipefail

LOG_FILE="${HOME}/bootstrap-$(date +%Y%m%d).log"
exec > >(tee -a "$LOG_FILE") 2>&1

handle_error() {
    echo "❌ Error occurred in script at line: $1"
    echo "💡 Check the log file: $LOG_FILE"
    exit 1
}
trap 'handle_error ${LINENO}' ERR

echo "🚀 Starting Ansible Bootstrap... ($(date +"%T"))"

export ANSIBLE_STDOUT_CALLBACK=default
export ANSIBLE_FORCE_COLOR=true

setup_github_auth() {
    echo "🔧 Checking GitHub CLI authentication..."
    if gh auth status &>/dev/null; then
        echo "✅ GitHub CLI is already authenticated."
        return 0
    fi

    echo "Starting device-based GitHub authentication..."
    if BROWSER=false gh auth login --web -h github.com -p https -s read:org,repo,workflow; then
        echo "✅ GitHub authentication successful!"
        return 0
    else
        echo "❌ GitHub authentication failed."
        echo "You can manually run: BROWSER=false gh auth login --web"
        return 1
    fi
}

setup_git_config() {
    echo "🔧 Setting up Git configuration..."

    local current_name
    current_name=$(git config --global --get user.name 2>/dev/null || echo "")
    if [ -z "${current_name// }" ]; then
        echo "Please enter your Git user name:"
        read -r git_name < /dev/tty
        git config --global user.name "$git_name"
        echo "✅ Set Git user.name to: $git_name"
    else
        echo "✅ Git user.name already configured: $current_name"
    fi

    local current_email
    current_email=$(git config --global --get user.email 2>/dev/null || echo "")
    if [ -z "${current_email// }" ]; then
        echo "Please enter your Git user email:"
        read -r git_email < /dev/tty
        git config --global user.email "$git_email"
        echo "✅ Set Git user.email to: $git_email"
    else
        echo "✅ Git user.email already configured: $current_email"
    fi

    git config --global pull.rebase false
    git config --global init.defaultBranch main
    git config --global core.excludesfile "${HOME}/.gitignore_global"
    git config --global credential.helper '!gh auth git-credential'
    echo "✅ Git configuration complete!"
}

# --- Detect distribution and install Ansible + git + gh ---
if command -v pacman >/dev/null 2>&1; then
    echo "📦 Detected Arch-family distro (Arch/CachyOS/EndeavourOS), installing ansible-core, git, and github-cli..."
    sudo pacman -Syu --noconfirm --needed ansible-core git github-cli
elif command -v apt >/dev/null 2>&1; then
    echo "📦 Detected Debian/Ubuntu, installing ansible-core, git, and gh..."
    sudo apt update && sudo apt install -y ansible-core git gh
elif command -v dnf >/dev/null 2>&1; then
    echo "📦 Detected Fedora/RHEL, installing ansible-core, git, and gh..."
    sudo dnf install -y ansible-core git gh
else
    echo "❌ Unsupported distribution!"
    exit 1
fi

echo "✅ Core bootstrap dependencies installed!"

echo "📦 Installing required Ansible Galaxy collections..."
ansible-galaxy collection install community.general kewlfft.aur
echo "✅ Ansible collections installed!"

setup_git_config

if ! setup_github_auth; then
    exit 1
fi

echo ""
echo "🎉 Bootstrap complete! ($(date +"%T"))"
echo ""
echo "Next steps (pick the profiles you want):"
echo "  Minimal CLI base (any distro):"
echo "    ansible-pull -U https://github.com/mrbasa/ansible-bootstrap.git site.yml -K -l localhost --tags base"
echo ""
echo "  Full CachyOS/Arch KDE workstation:"
echo "    ansible-pull -U https://github.com/mrbasa/ansible-bootstrap.git site.yml -K -l localhost --tags base,dev,desktop,gaming,peripherals"
echo ""
echo "  Then apply dotfiles:"
echo "    fish -c 'chezmoi init --apply https://github.com/mrbasa/dotfiles.git'"
