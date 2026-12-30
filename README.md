# CaptainKamikaZ's NixOS Configuration

A modular NixOS configuration built with flakes, `flake-parts`, Home Manager, and a `shared/` + `features/` + `hosts/` architecture. Host-specific variables (`vars.nix`) live outside this Git repository in `/etc/nixos` and are passed in via a local `hostVars` flake input.

---

## ✨ Goals

- Consistent baseline configuration across all machines
- Optional feature modules toggled per host
- Clean separation between system-level and user-level configuration
- Declarative desktop environments (Umbriel + Noctalia)
- Machine-specific variables kept out of Git via `--override-input hostVars path:/etc/nixos`
- Reproducible builds using pure flakes

---

## 📁 Repository Structure

```text
.
├── flake.nix
├── flake.lock
├── default-vars/
│   └── flake.nix             # Empty fallback input so checks/clones work without /etc/nixos
├── vars.example.nix          # Template for /etc/nixos/vars.nix (tracked)
├── install.sh                # Interactive setup script
├── dotfiles/
└── modules/
    ├── hosts/
    │   ├── default/          # Generic host target driven by hostVars.vars
    │   ├── desktop/
    │   ├── laptop/           # Flake target: hp-laptop
    │   ├── predator/
    │   └── thinkpad/
    ├── shared/               # Always-on system modules
    ├── features/             # Optional feature modules
    └── home/                 # Home Manager modules
```

External per-machine files (outside this repo):

```text
/etc/nixos/
├── flake.nix                 # Exposes `{ vars = import ./vars.nix; }`
└── vars.nix                  # Machine-specific user, Git, locale, GPU & monitor settings
```

---

## 🚀 Quickstart

### Option A: Interactive Setup (`./install.sh`)

Works on both an existing NixOS system and a NixOS Live ISO (with your target root mounted at `/mnt`):

```bash
git clone <repo-url>
cd multi-machine-nix
./install.sh
```

The script will:
1. Ensure `/etc/nixos` exists (or `/mnt/etc/nixos` on a Live ISO).
2. Seed `/etc/nixos/vars.nix` from `vars.example.nix` if it doesn't already exist (never overwriting an existing file), and optionally let you customize it interactively.
3. Create `/etc/nixos/flake.nix` if it doesn't already exist.
4. Generate `modules/hosts/default/hardware-configuration.nix` (or `hardware.nix` for an existing named host) and register it with `git add -N`.
5. Optionally run `nixos-rebuild switch --flake .#<target> --override-input hostVars path:/etc/nixos` (or `nixos-install` on a Live ISO).

### Option B: Manual Setup

1. Create `/etc/nixos/vars.nix` and `/etc/nixos/flake.nix`:

   ```bash
   sudo mkdir -p /etc/nixos
   sudo cp vars.example.nix /etc/nixos/vars.nix
   sudo $EDITOR /etc/nixos/vars.nix

   sudo tee /etc/nixos/flake.nix >/dev/null <<'EOF'
   {
     outputs = _: {
       vars = import ./vars.nix;
     };
   }
   EOF
   ```

2. Generate your hardware configuration for the generic `default` host:

   ```bash
   # Existing NixOS system
   nixos-generate-config --show-hardware-config > modules/hosts/default/hardware-configuration.nix

   # Or from a Live ISO with target root mounted at /mnt
   nixos-generate-config --root /mnt --show-hardware-config > modules/hosts/default/hardware-configuration.nix

   git add -N modules/hosts/default/hardware-configuration.nix
   ```

3. Verify and apply:

   ```bash
   nix flake check --no-build --override-input hostVars path:/etc/nixos
   nixos-rebuild dry-build --flake .#default --override-input hostVars path:/etc/nixos
   sudo nixos-rebuild switch --flake .#default --override-input hostVars path:/etc/nixos
   ```

> **Note:** On existing hosts, the `nrs` fish shell alias already includes `--override-input hostVars path:/etc/nixos`.

> **Note:** `flake.nix` exposes both `.#default` and `.#<host.hostname>` (when it does not collide with an existing host name), so you don't need to edit `flake.nix` for a new machine.

> **Security tip:** Because `path:/etc/nixos` copies the whole `/etc/nixos` directory into the world-readable `/nix/store`, avoid storing plaintext secret files (such as credentials or keys) in `/etc/nixos`.

---

## ⚙️ `vars.nix` Schema

See [vars.example.nix](vars.example.nix):

- `username`, `fullName`, `email` — primary user account, greeter sync user, and Git identity
- `timeZone`, `locale` — system timezone and `i18n.defaultLocale`
- `stateVersion` — NixOS & Home Manager `stateVersion` for fresh installs (existing hosts keep their own pinned `system.stateVersion`)
- `host.hostname` — hostname for the `default` host target
- `host.gpu` — `"amd"`, `"nvidia"`, or `"intel"`
- `host.boot` — optional bootloader settings for the `default` host target (`mode = "uefi" | "bios"`, `efiSysMountPoint = "/boot"`, `grubDevice = "/dev/sda"`); defaults to UEFI `systemd-boot` if omitted
- `host.monitors` — optional list of Umbriel monitor configs (`name`, `mode`, `scale`, `transform`, `position`); leave `[]` to auto-detect

---

## 🖥️ Adding a Dedicated Machine

For a permanent multi-machine host alongside `desktop`, `hp-laptop`, `thinkpad`, and `predator`:

1. Create `modules/hosts/<name>/default.nix` (plus `hardware.nix`, `boot.nix`, `networking.nix`, and `gpu.nix`).
2. Enable the desired features (for example, `features.desktop.enable = true;`).
3. Register it under `baseHosts` in `flake.nix`.
4. Rebuild with:

   ```bash
   sudo nixos-rebuild switch --flake .#<name> --override-input hostVars path:/etc/nixos
   ```
