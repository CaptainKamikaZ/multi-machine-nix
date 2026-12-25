#!/usr/bin/env bash
set -euo pipefail

# Ensure we run from the repository root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

escape_nix_string() {
  local s="$1"
  s=${s//\\/\\\\}
  s=${s//\"/\\\"}
  s=${s//\$\{/\\\$\{}
  printf '%s' "${s}"
}

is_live_iso() {
  if [ -d /mnt/etc/nixos ]; then
    return 0
  fi
  if command -v mountpoint >/dev/null 2>&1 && mountpoint -q /mnt; then
    return 0
  fi
  return 1
}

run_as_root() {
  if [ "${EUID}" -eq 0 ]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    echo "Error: root privileges or 'sudo' are required to run: $*" >&2
    exit 1
  fi
}

echo "=== NixOS Flake Initial Setup ==="

# Prompt for user & system settings
while true; do
  read -rp "Username [user]: " USERNAME
  USERNAME=${USERNAME:-user}
  if [[ -n "${USERNAME}" ]]; then
    break
  fi
  echo "Username cannot be empty."
done

read -rp "Full Name (for Git) [Nix User]: " FULLNAME
FULLNAME=${FULLNAME:-Nix User}

read -rp "Email (for Git) [user@example.com]: " EMAIL
EMAIL=${EMAIL:-user@example.com}

while true; do
  read -rp "Hostname [nixos]: " HOSTNAME
  HOSTNAME=${HOSTNAME:-nixos}
  if [[ -n "${HOSTNAME}" ]]; then
    break
  fi
  echo "Hostname cannot be empty."
done

read -rp "Timezone [America/Chicago]: " TIMEZONE
TIMEZONE=${TIMEZONE:-America/Chicago}

read -rp "Locale [en_US.UTF-8]: " LOCALE
LOCALE=${LOCALE:-en_US.UTF-8}

while true; do
  read -rp "GPU driver (amd/nvidia/intel) [amd]: " GPU
  GPU=${GPU:-amd}
  GPU="${GPU,,}"
  case "${GPU}" in
    amd|nvidia|intel)
      break
      ;;
    *)
      echo "Please enter one of: amd, nvidia, intel."
      ;;
  esac
done

read -rp "NixOS stateVersion (leave blank for 26.05) [26.05]: " STATE_VERSION
STATE_VERSION=${STATE_VERSION:-26.05}

# Escape values safely for Nix double-quoted strings
ESC_USERNAME="$(escape_nix_string "${USERNAME}")"
ESC_FULLNAME="$(escape_nix_string "${FULLNAME}")"
ESC_EMAIL="$(escape_nix_string "${EMAIL}")"
ESC_TIMEZONE="$(escape_nix_string "${TIMEZONE}")"
ESC_LOCALE="$(escape_nix_string "${LOCALE}")"
ESC_STATE_VERSION="$(escape_nix_string "${STATE_VERSION}")"
ESC_HOSTNAME="$(escape_nix_string "${HOSTNAME}")"
ESC_GPU="$(escape_nix_string "${GPU}")"

# 1. Generate vars.nix
WRITE_VARS=true
if [ -f vars.nix ]; then
  read -rp "vars.nix already exists. Overwrite it? (y/N): " OVERWRITE_VARS
  if [[ ! "${OVERWRITE_VARS}" =~ ^[Yy]$ ]]; then
    WRITE_VARS=false
    echo "-> Keeping existing vars.nix"
  fi
fi

if [ "${WRITE_VARS}" = true ]; then
  cat > vars.nix <<EOF
{
  username = "${ESC_USERNAME}";
  fullName = "${ESC_FULLNAME}";
  email = "${ESC_EMAIL}";
  timeZone = "${ESC_TIMEZONE}";
  locale = "${ESC_LOCALE}";
  stateVersion = "${ESC_STATE_VERSION}";

  host = {
    hostname = "${ESC_HOSTNAME}";
    gpu = "${ESC_GPU}";
    monitors = [];
  };
}
EOF
  echo "-> Wrote vars.nix"
fi

# 2. Map hostname to repository host directory & hardware config path
case "${HOSTNAME}" in
  hp-laptop)
    HOST_DIR="modules/hosts/laptop"
    HW_PATH="${HOST_DIR}/hardware.nix"
    FLAKE_TARGET="hp-laptop"
    ;;
  desktop|thinkpad|predator)
    HOST_DIR="modules/hosts/${HOSTNAME}"
    HW_PATH="${HOST_DIR}/hardware.nix"
    FLAKE_TARGET="${HOSTNAME}"
    ;;
  *)
    HOST_DIR="modules/hosts/default"
    HW_PATH="${HOST_DIR}/hardware-configuration.nix"
    FLAKE_TARGET="default"
    ;;
esac

mkdir -p "${HOST_DIR}"

WRITE_HW=true
if [ -f "${HW_PATH}" ]; then
  read -rp "${HW_PATH} already exists. Regenerate it? (y/N): " OVERWRITE_HW
  if [[ ! "${OVERWRITE_HW}" =~ ^[Yy]$ ]]; then
    WRITE_HW=false
    echo "-> Keeping existing ${HW_PATH}"
  fi
fi

if [ "${WRITE_HW}" = true ]; then
  if ! command -v nixos-generate-config >/dev/null 2>&1; then
    echo "Error: 'nixos-generate-config' not found. Run this on NixOS or a NixOS Live ISO." >&2
    exit 1
  fi

  if is_live_iso; then
    echo "-> Live ISO detected: generating hardware config from /mnt into ${HW_PATH}..."
    nixos-generate-config --root /mnt --show-hardware-config > "${HW_PATH}"
  else
    echo "-> Existing system detected: generating hardware config into ${HW_PATH}..."
    nixos-generate-config --show-hardware-config > "${HW_PATH}"
  fi
fi

# 3. Intent-to-add generated files so pure flake evaluation can see them
if command -v git >/dev/null 2>&1 && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  # -f is required for vars.nix because it is listed in .gitignore
  git add -f -N vars.nix
  if [ -f "${HW_PATH}" ]; then
    git add -N "${HW_PATH}"
  fi
  echo "-> Registered vars.nix and ${HW_PATH} with git intent-to-add"
  echo "   (Note: do NOT commit vars.nix; it stays local and gitignored.)"
fi

# 4. Build or install
if is_live_iso; then
  INSTALL_CMD=(nixos-install --flake ".#${FLAKE_TARGET}")
  CHECK_BIN="nixos-install"
else
  INSTALL_CMD=(nixos-rebuild switch --flake ".#${FLAKE_TARGET}")
  CHECK_BIN="nixos-rebuild"
fi

echo "-> Flake target: .#${FLAKE_TARGET}"
read -rp "Apply configuration now with '${INSTALL_CMD[*]}'? (y/N): " APPLY
if [[ "${APPLY}" =~ ^[Yy]$ ]]; then
  if ! command -v "${CHECK_BIN}" >/dev/null 2>&1; then
    echo "Error: '${CHECK_BIN}' not found in PATH." >&2
    exit 1
  fi
  if is_live_iso && command -v mountpoint >/dev/null 2>&1 && ! mountpoint -q /mnt; then
    echo "Error: /mnt is not mounted. Mount your target root filesystem before running nixos-install." >&2
    exit 1
  fi
  run_as_root "${INSTALL_CMD[@]}"
else
  echo "Setup complete."
  echo "Next steps:"
  echo "  1. Optionally verify evaluation: nix flake check --no-build"
  echo "  2. Apply configuration:        sudo ${INSTALL_CMD[*]}"
fi
