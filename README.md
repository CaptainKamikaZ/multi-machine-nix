# CaptainKamikaZ's NixOS Configuration

A modular NixOS configuration built with flakes, `flake-parts`, Home Manager, and a `shared/` + `features/` + `hosts/` architecture. Supports multiple machines plus a portable `default` host configured through a local `vars.nix` file.

---

## ✨ Goals

- Consistent baseline configuration across all machines
- Optional feature modules toggled per host
- Clean separation between system-level and user-level configuration
- Declarative desktop environments (Umbriel + Noctalia)
- Easy onboarding for new users via `vars.nix` and `install.sh`
- Reproducible builds using flakes

---

## 📁 Repository Structure

```text
.
├── flake.nix
├── flake.lock
├── vars.example.nix          # Template for local user/host variables (tracked)
├── install.sh                # Interactive setup script
├── dotfiles/
└── modules/
    ├── hosts/
    │   ├── default/          # Generic host target driven by vars.nix
    │   ├── desktop/
    │   ├── laptop/           # Flake target: hp-laptop
    │   ├── predator/
    │   └── thinkpad/
    ├── shared/               # Always-on system modules
    ├── features/             # Optional feature modules
    └── home/                 # Home Manager modules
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
1. Prompt for your username, Git name/email, hostname, timezone, locale, GPU driver (`amd`/`nvidia`/`intel`), and `stateVersion`.
2. Write a local, gitignored `vars.nix`.
3. Generate `modules/hosts/default/hardware-configuration.nix` (or `hardware.nix` for an existing named host).
4. Run `git add -f -N vars.nix` and `git add -N <hardware-config>` so pure flake evaluation can see them without staging their contents.
5. Optionally run `nixos-install --flake .#<target>` (Live ISO) or `nixos-rebuild switch --flake .#<target>` (existing system).

### Option B: Manual Setup (`vars.example.nix`)

1. Copy the template and edit your values:

   ```bash
   cp vars.example.nix vars.nix
   $EDITOR vars.nix
   ```

2. Generate your hardware configuration for the generic `default` host:

   ```bash
   # Existing NixOS system
   nixos-generate-config --show-hardware-config > modules/hosts/default/hardware-configuration.nix

   # Or from a Live ISO with target root mounted at /mnt
   nixos-generate-config --root /mnt --show-hardware-config > modules/hosts/default/hardware-configuration.nix
   ```

3. Expose the local files to pure flake evaluation (without committing `vars.nix`):

   ```bash
   git add -f -N vars.nix
   git add -N modules/hosts/default/hardware-configuration.nix
   ```

4. Check and apply:

   ```bash
   nix flake check --no-build
   sudo nixos-rebuild switch --flake .#default
   ```

> **Note:** `flake.nix` exposes both `.#default` and `.#<vars.host.hostname>` (when it does not collide with an existing host name), so you don't need to edit `flake.nix` for a new machine.

> **Important:** `vars.nix` is listed in `.gitignore`. Keep it local and do not commit it after running `git add -f -N vars.nix`.

---

## ⚙️ `vars.nix` Schema

See [vars.example.nix](vars.example.nix):

- `username`, `fullName`, `email` — primary user account, greeter sync user, and Git identity
- `timeZone`, `locale` — system timezone and `i18n.defaultLocale`
- `stateVersion` — NixOS & Home Manager `stateVersion` for fresh installs (existing hosts keep their own pinned `system.stateVersion`)
- `host.hostname` — hostname for the `default` host target
- `host.gpu` — `"amd"`, `"nvidia"`, or `"intel"`
- `host.monitors` — optional list of Umbriel monitor configs (`name`, `mode`, `scale`, `transform`, `position`); leave `[]` to auto-detect

---

## 🖥️ Adding a Dedicated Machine

For a permanent multi-machine host alongside `desktop`, `hp-laptop`, `thinkpad`, and `predator`:

1. Create `modules/hosts/<name>/default.nix` (plus `hardware.nix`, `boot.nix`, `networking.nix`, and `gpu.nix`).
2. Enable the desired features (for example, `features.desktop.enable = true;`).
3. Register it under `baseHosts` in `flake.nix`.
4. Rebuild with:

   ```bash
   sudo nixos-rebuild switch --flake .#<name>
   ```
