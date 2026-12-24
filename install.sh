#!/usr/bin/env bash
set -euo pipefail

echo "=== NixOS Flake Initial Setup ==="

read -rp "Username [user]: " USERNAME
USERNAME=${USERNAME:-user}

read -rp "Full Name (for Git) [Nix User]: " FULLNAME
FULLNAME=${FULLNAME:-"Nix User"}

read -rp "Email (for Git) [user@example.com]: " EMAIL
EMAIL=${EMAIL:-"user@example.com"}

read -rp "Hostname [nixos]: " HOSTNAME
HOSTNAME=${HOSTNAME:-nixos}

read -rp "Timezone [America/Chicago]: " TIMEZONE
TIMEZONE=${TIMEZONE:-"America/Chicago"}

read -rp "GPU driver (amd/nvidia/intel) [amd]: " GPU
GPU=${GPU:-amd}

# 1. Generate vars.nix
cat > vars.nix <<EOF
{
  username = "${USERNAME}";
  fullName = "${FULLNAME}";
  email = "${EMAIL}";
  timeZone = "${TIMEZONE}";
  locale = "en_US.UTF-8";

  host = {
    hostname = "${HOSTNAME}";
    gpu = "${GPU}";
    monitors = [];
  };
}
EOF
echo "-> Wrote vars.nix"

# 2. Generate hardware-configuration.nix for the target host
HOST_DIR="modules/hosts/${HOSTNAME}"
mkdir -p "${HOST_DIR}"

if [ -d /mnt/etc/nixos ] || mountpoint -q /mnt; then
  echo "-> Live ISO detected: generating hardware config under /mnt..."
  nixos-generate-config --root /mnt --show-hardware-config > "${HOST_DIR}/hardware-configuration.nix"
else
  echo "-> Existing system detected: generating hardware config..."
  nixos-generate-config --show-hardware-config > "${HOST_DIR}/hardware-configuration.nix"
fi

# 3. Stage files so pure Flake evaluation can see them
git add -N vars.nix "${HOST_DIR}/hardware-configuration.nix" 2>/dev/null || true

# 4. Build or install
read -rp "Apply configuration now? (y/N): " APPLY
if [[ "${APPLY}" =~ ^[Yy]$ ]]; then
  if mountpoint -q /mnt; then
    sudo nixos-install --flake ".#${HOSTNAME}"
  else
    sudo nixos-rebuild switch --flake ".#${HOSTNAME}"
  fi
else
  echo "Setup complete. Run 'sudo nixos-rebuild switch --flake .#${HOSTNAME}' when ready."
fi
