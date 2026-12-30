# Ansible Bootstrap

Arch-first, profile-split Ansible setup for provisioning Linux workstations (CachyOS / EndeavourOS + KDE Plasma) and lightweight cross-distro CLI environments (Arch, Debian/Ubuntu, Fedora/RHEL).

Designed to pair with [MrBasa/dotfiles](https://github.com/MrBasa/dotfiles) (managed by [Chezmoi](https://www.chezmoi.io/)).

## Quick Start

1. **Bootstrap Ansible, Git, GitHub CLI, and Galaxy collections:**
   ```bash
   curl -sSL https://raw.githubusercontent.com/mrbasa/ansible-bootstrap/main/bootstrap-ansible.sh | bash
   ```

2. **Apply profiles via `ansible-pull`:**

   **Minimal CLI base (any supported distro — Arch, Debian, Fedora):**
   ```bash
   ansible-pull -U https://github.com/mrbasa/ansible-bootstrap.git site.yml -K -l localhost --tags base
   ```

   **Full CachyOS / Arch KDE workstation (e.g. `mistral`, `Zephyr`):**
   ```bash
   ansible-pull -U https://github.com/mrbasa/ansible-bootstrap.git site.yml -K -l localhost --tags base,dev,desktop,gaming,peripherals
   ```

3. **Apply personal dotfiles with Chezmoi:**
   ```bash
   chezmoi init --apply https://github.com/mrbasa/dotfiles.git
   ```

## Profiles (`site.yml` Tags)

| Tag | Distro Scope | What It Installs / Configures |
|---|---|---|
| `base` | Arch, Debian, Fedora | Lightweight CLI tools (`zsh`, `sheldon`, `starship`, `zsh-completions`, `lsd`, `bat`, `git-delta`, `fzf`, `zoxide`, `ripgrep`, `fd`, `jq`, `duf`, `entr`, `tealdeer`, `btop`, `micro`, `vivid`, `trash-cli`, `fastfetch`, `mc`, `zellij`, `chezmoi`, FiraCode Nerd Font), wires `core.excludesfile`, sets default login shell (`default_shell`, currently `zsh`). |
| `dev` | Arch-first (+ cross-distro build fallback) | `base-devel`, `cmake`, `python`, `uv`, `go`, `rust`, `fnm`, `npm`, `podman`, `podman-compose`, `distrobox`, `github-cli`, `gitleaks`, `meld`, `restic`, `rclone`, `wireguard-tools`, `wl-clipboard`, `obsidian`, `cursor-bin`, `antigravity`, `antigravity-cli`, `antigravity-ide`, `shellcheck-bin`. |
| `desktop` | Arch / CachyOS | KDE Plasma utilities (`yakuake`, `kate`, `okular`, `gwenview`, `haruna`, `filelight`, `ark`, `spectacle`, `pinta`, `kdeconnect`, `kio-admin`, `kio-gdrive`, `krdp`, `krdc`, `wol`, thumbnailers, Noto fonts), `vivaldi`, `discord`, `syncthing`, `python-dbus`, `python-gobject`, `ricercar`, Flathub user Flatpaks (`Flatseal`, `Gear Lever`), `/etc/systemd/logind.conf.d/99-inhibit-delay.conf`, and LAN-only KRdp firewall rule (`ufw` or `firewalld`). |
| `gaming` | Arch / CachyOS | `steam`, `mangohud`, `goverlay`, `protonplus`, `protontricks`, Flathub `ESO AddOn Manager`, and `vm.max_map_count` guard (respects `cachyos-settings`; leaves GPU drivers to the OS installer; intentionally omits Feral `gamemode` due to CachyOS `ananicy-cpp` conflict — use `game-performance %command%`). |
| `peripherals` | Arch / CachyOS | `solaar` (Logitech G915), `openrazer` + `input-remapper` (Razer Naga Pro), `arctis-sound-manager` (SteelSeries Arctis Nova 7), `openrgb`, noise suppression filters, `openrazer`/`input` groups, and `/etc/udev/rules.d/{90-uinput,99-arctis-force}.rules`. |

## Architecture

- [`site.yml`](site.yml): Master entrypoint invoking composable roles by tag.
- [`roles/common/tasks/install_packages.yml`](roles/common/tasks/install_packages.yml): Shared FQCN package engine (batched OS installs with per-package fallback and failure logging to `~/ansible_package_failures.log`, AUR via `kewlfft.aur` using `paru`/`yay`/`makepkg`, and Flathub user Flatpaks).
- [`roles/common/tasks/aur_setup.yml`](roles/common/tasks/aur_setup.yml): Arch-only `aur_builder` user and passwordless `pacman` sudoers.
- [`requirements.yml`](requirements.yml): Galaxy collections (`community.general`, `kewlfft.aur`).

## Troubleshooting

- Dry-run any profile before applying:
  ```bash
  ansible-playbook -i inventory_local site.yml -K --check --diff --tags base,dev
  ```
- Override defaults with `-e`, e.g. `-e configure_default_shell=false`, `-e default_shell=bash`, or `-e enable_flathub=false`.
- Any individual package failures are logged to `~/ansible_package_failures.log` so the rest of the run can finish cleanly.
