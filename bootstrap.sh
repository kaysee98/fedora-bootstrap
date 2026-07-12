#!/usr/bin/env bash
# Fedora 44 first-boot bootstrap — ASUS ROG Zephyrus G16 (RTX 5070 Ti)
# Tracking: KAY-308
#
# Run on a fresh Fedora Workstation install (after connecting to wifi):
#   curl -fsSL https://raw.githubusercontent.com/kaysee98/fedora-bootstrap/main/bootstrap.sh | bash
#
# Safe to re-run; every section tolerates already-done state.
set -uo pipefail

log() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }

. /etc/os-release
if [[ "${ID}" != "fedora" ]]; then echo "This script is for Fedora only." >&2; exit 1; fi

log "System update"
sudo dnf -y upgrade --refresh

log "RPM Fusion (free + nonfree)"
sudo dnf -y install \
  "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm" \
  "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm" 2>/dev/null || true

log "Multimedia codecs"
sudo dnf -y swap ffmpeg-free ffmpeg --allowerasing || true
sudo dnf -y group upgrade multimedia --setopt="install_weak_deps=False" --exclude=PackageKit-gstreamer-plugin || true

log "NVIDIA driver (akmod, RTX 5070 Ti / Blackwell)"
sudo dnf -y install akmod-nvidia xorg-x11-drv-nvidia-cuda
# Secure Boot is ON on this machine: sign the kernel modules and queue MOK enrollment.
# mokutil will ask you to CREATE A ONE-TIME PASSWORD — remember it, you'll type it
# once at the blue MOK Manager screen on the next reboot (Enroll MOK -> Continue -> password).
sudo kmodgenca -a || true
sudo mokutil --import /etc/pki/akmods/certs/public_key.der || true

log "ASUS ROG tooling (asusctl + supergfxctl via asus-linux COPR)"
sudo dnf -y copr enable lukenukem/asus-linux
sudo dnf -y install asusctl supergfxctl
sudo dnf -y install asusctl-rog-gui || true
sudo systemctl enable --now asusd 2>/dev/null || true
sudo systemctl enable --now supergfxd 2>/dev/null || true
asusctl -c 80 2>/dev/null || true   # battery charge limit 80%

log "Claude Code"
command -v claude >/dev/null 2>&1 || curl -fsSL https://claude.ai/install.sh | bash

log "Claude Desktop (unofficial repackage of Anthropic's official Linux build)"
sudo curl -fsSL https://pkg.claude-desktop-debian.dev/rpm/claude-desktop-unofficial.repo -o /etc/yum.repos.d/claude-desktop-unofficial.repo
sudo dnf -y install claude-desktop-unofficial

log "Core CLI + desktop tools"
sudo dnf -y install git gh ripgrep fzf jq htop nodejs npm python3-pip \
  syncthing flameshot easyeffects solaar util-linux-user

log "Containers (podman with docker CLI compatibility)"
sudo dnf -y install podman podman-docker podman-compose
sudo touch /etc/containers/nodocker 2>/dev/null || true   # silence the "emulating docker" banner

log "Syncthing (user service — pairs with homelab hub for vault sync)"
systemctl --user enable --now syncthing.service || true

log "Flathub + desktop apps"
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install -y --noninteractive flathub \
  md.obsidian.Obsidian \
  com.discordapp.Discord \
  com.bitwarden.desktop \
  org.videolan.VLC \
  com.obsproject.Studio \
  com.heroicgameslauncher.hgl || true

log "Steam (RPM Fusion)"
sudo dnf -y install steam || true

log "DONE — manual steps remaining"
cat <<'EOF'

  1. REBOOT NOW. Blue "MOK Manager" screen appears -> Enroll MOK -> Continue
     -> yes -> type the password you set above -> reboot. NVIDIA driver loads
     after this (verify: nvidia-smi).
  2. gh auth login          (GitHub)
  3. claude                 (Claude Code login; then it can drive the rest)
  4. Syncthing: http://localhost:8384 -> pair with the homelab hub
  5. Proton Mail/Pass/VPN: flatpak or rpm from proton.me as needed
  6. EasyEffects: import your EqualizerAPO curve manually
  7. Dictation (Wispr Flow replacement): try Handy or LinuxWhispr — see README

EOF
