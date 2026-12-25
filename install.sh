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

detect_boot_mode() {
  if [ -d /sys/firmware/efi/efivars ] || [ -d /sys/firmware/efi ]; then
    printf '%s' "uefi"
  else
    printf '%s' "bios"
  fi
}

detect_grub_device() {
  local root_path="/"
  if is_live_iso; then
    root_path="/mnt"
  fi

  local root_src=""
  if command -v findmnt >/dev/null 2>&1; then
    root_src="$(findmnt -no SOURCE "${root_path}" 2>/dev/null || true)"
  fi

  if [ -n "${root_src}" ] && command -v lsblk >/dev/null 2>&1; then
    local pkname=""
    pkname="$(lsblk -no PKNAME "${root_src}" 2>/dev/null | head -n 1 || true)"
    if [ -n "${pkname}" ]; then
      printf '/dev/%s' "${pkname}"
      return 0
    fi
  fi

  printf '%s' "/dev/sda"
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

if is_live_iso; then
  HOST_VARS_DIR="/mnt/etc/nixos"
else
  HOST_VARS_DIR="/etc/nixos"
fi

# 1. Ensure external hostVars directory exists
run_as_root mkdir -p "${HOST_VARS_DIR}"

VARS_FILE="${HOST_VARS_DIR}/vars.nix"
VARS_FLAKE="${HOST_VARS_DIR}/flake.nix"
HOSTNAME=""

# 2. Seed vars.nix outside the repo if it does not already exist
if [ -f "${VARS_FILE}" ]; then
  echo "-> Found existing ${VARS_FILE}; leaving it untouched."
else
  run_as_root cp vars.example.nix "${VARS_FILE}"
  echo "-> Seeded ${VARS_FILE} from vars.example.nix"

  read -rp "Customize ${VARS_FILE} interactively now? (y/N): " CUSTOMIZE
  if [[ "${CUSTOMIZE}" =~ ^[Yy]$ ]]; then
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

    DETECTED_BOOT_MODE="$(detect_boot_mode)"
    while true; do
      read -rp "Boot mode (uefi/bios) [${DETECTED_BOOT_MODE}]: " BOOT_MODE
      BOOT_MODE=${BOOT_MODE:-${DETECTED_BOOT_MODE}}
      BOOT_MODE="${BOOT_MODE,,}"
      case "${BOOT_MODE}" in
        uefi|bios)
          break
          ;;
        *)
          echo "Please enter one of: uefi, bios."
          ;;
      esac
    done

    EFI_MOUNT="/boot"
    GRUB_DEVICE="/dev/sda"
    if [ "${BOOT_MODE}" = "uefi" ]; then
      read -rp "EFI system mount point [/boot]: " EFI_MOUNT
      EFI_MOUNT=${EFI_MOUNT:-/boot}
    else
      DETECTED_GRUB_DEVICE="$(detect_grub_device)"
      read -rp "GRUB install disk [${DETECTED_GRUB_DEVICE}]: " GRUB_DEVICE
      GRUB_DEVICE=${GRUB_DEVICE:-${DETECTED_GRUB_DEVICE}}
    fi

    ESC_USERNAME="$(escape_nix_string "${USERNAME}")"
    ESC_FULLNAME="$(escape_nix_string "${FULLNAME}")"
    ESC_EMAIL="$(escape_nix_string "${EMAIL}")"
    ESC_TIMEZONE="$(escape_nix_string "${TIMEZONE}")"
    ESC_LOCALE="$(escape_nix_string "${LOCALE}")"
    ESC_STATE_VERSION="$(escape_nix_string "${STATE_VERSION}")"
    ESC_HOSTNAME="$(escape_nix_string "${HOSTNAME}")"
    ESC_GPU="$(escape_nix_string "${GPU}")"
    ESC_BOOT_MODE="$(escape_nix_string "${BOOT_MODE}")"

    if [ "${BOOT_MODE}" = "uefi" ]; then
      ESC_EFI_MOUNT="$(escape_nix_string "${EFI_MOUNT}")"
      BOOT_BLOCK=$(cat <<BOOTEOF
    boot = {
      mode = "${ESC_BOOT_MODE}";
      efiSysMountPoint = "${ESC_EFI_MOUNT}";
    };
BOOTEOF
)
    else
      ESC_GRUB_DEVICE="$(escape_nix_string "${GRUB_DEVICE}")"
      BOOT_BLOCK=$(cat <<BOOTEOF
    boot = {
      mode = "${ESC_BOOT_MODE}";
      grubDevice = "${ESC_GRUB_DEVICE}";
    };
BOOTEOF
)
    fi

    run_as_root tee "${VARS_FILE}" >/dev/null <<EOF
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
${BOOT_BLOCK}
    monitors = [];
  };
}
EOF
    echo "-> Updated ${VARS_FILE}"
  else
    echo "   Edit ${VARS_FILE} before rebuilding."
  fi
fi

# 3. Create minimal external flake.nix if it does not already exist
if [ -f "${VARS_FLAKE}" ]; then
  echo "-> Found existing ${VARS_FLAKE}; leaving it untouched."
else
  run_as_root tee "${VARS_FLAKE}" >/dev/null <<'EOF'
{
  outputs = _: {
    vars = import ./vars.nix;
  };
}
EOF
  echo "-> Created ${VARS_FLAKE}"
fi

# 4. Determine target host directory & hardware config path
if [ -z "${HOSTNAME}" ]; then
  read -rp "Hostname / flake target [default]: " HOSTNAME
  HOSTNAME=${HOSTNAME:-default}
fi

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

# 5. Intent-to-add generated hardware config so pure flake evaluation can see it
if [ -f "${HW_PATH}" ] && command -v git >/dev/null 2>&1 && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git add -N "${HW_PATH}"
  echo "-> Registered ${HW_PATH} with git intent-to-add"
fi

# 6. Build or install using external hostVars flake input
OVERRIDE_ARGS=(--override-input hostVars "path:${HOST_VARS_DIR}")
if is_live_iso; then
  INSTALL_CMD=(nixos-install --flake ".#${FLAKE_TARGET}" "${OVERRIDE_ARGS[@]}")
  CHECK_BIN="nixos-install"
else
  INSTALL_CMD=(nixos-rebuild switch --flake ".#${FLAKE_TARGET}" "${OVERRIDE_ARGS[@]}")
  CHECK_BIN="nixos-rebuild"
fi

echo "-> Flake target: .#${FLAKE_TARGET} (hostVars: path:${HOST_VARS_DIR})"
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
  echo "  1. Verify evaluation:  nix flake check --no-build ${OVERRIDE_ARGS[*]}"
  echo "  2. Apply config:       sudo ${INSTALL_CMD[*]}"
fi
