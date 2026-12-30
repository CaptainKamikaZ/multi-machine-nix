# modules/features/desktopApps/default.nix
{ config, lib, ... }:

let
  cfg = config.features.desktopApps;
in
{
  config = lib.mkIf cfg.enable {
    # Enable dynamic linker shim for prebuilt VS Code extension binaries
    programs.nix-ld.enable = true;

    home-manager.sharedModules = [
      ./packages.nix
      ./vscode.nix
      ./zathura.nix
    ];
  };
}
