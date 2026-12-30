{ config, pkgs, lib, inputs, self, ... }:

{
  _module.args.device = "predator";

  imports = [
    ./hardware.nix
    ./boot.nix
    ./networking.nix
    ./gpu.nix
    ./services.nix
    ./users.nix

    # Shared defaults (flake‑relative)
    "${inputs.self}/modules/shared/system.nix"
    "${inputs.self}/modules/shared/nix.nix"
    "${inputs.self}/modules/shared/packages.nix"
    "${inputs.self}/modules/shared/users.nix"
    "${inputs.self}/modules/shared/grub-theme.nix"

    # Features
    "${inputs.self}/modules/features/default.nix"
  ];

  features.gaming.enable = true;
  features.desktop.enable = true;
  features.desktopApps.enable = true;
  features.printing.enable = true;
  features.study.enable = true;
  features.education.enable = true;

  system.stateVersion = "26.05";
}
