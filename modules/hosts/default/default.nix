{ config, pkgs, lib, inputs, self, vars, ... }:

{
  imports =
    lib.optional (builtins.pathExists ./hardware-configuration.nix) ./hardware-configuration.nix
    ++ [
      ./boot.nix
      ./networking.nix
      ./gpu.nix

      # Shared defaults (flake-relative)
      "${inputs.self}/modules/shared/system.nix"
      "${inputs.self}/modules/shared/nix.nix"
      "${inputs.self}/modules/shared/packages.nix"
      "${inputs.self}/modules/shared/users.nix"
      "${inputs.self}/modules/shared/grub-theme.nix"

      # Features
      "${inputs.self}/modules/features/default.nix"
    ];

  # Sensible baseline features for new installations
  features.desktop.enable = true;
  features.sddm.enable = false;
  features.printing.enable = true;

  system.stateVersion = vars.stateVersion or "26.05";
}
