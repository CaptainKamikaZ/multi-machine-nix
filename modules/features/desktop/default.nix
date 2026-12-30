# modules/features/desktop/default.nix
{ config, lib, pkgs, inputs, username, ... }:

let
  cfg = config.features.desktop;
in
{
  imports = [ 
    inputs.umbriel.nixosModules.default 
    inputs.noctalia.nixosModules.default
    ./audio.nix
    ./fonts.nix
    ./luciole.nix
  ];

  config = lib.mkIf cfg.enable {
    # System-level compositor enablement
    programs.umbriel.enable = true;
    xdg.portal = {
      enable = true;
      extraPortals = [
        inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.default
        pkgs.xdg-desktop-portal-gtk
      ];
      config = {
        common = {
          # Fallback order for portal requests (tries Umbriel first, then GTK)
          default = [ "umbriel" "gtk" ];
        };
      };
    };
    programs.noctalia.recommendedServices.enable = true;

    # System-level greeter setup
    services.displayManager.noctalia-greeter = {
      enable = true;
      package = inputs.noctalia-greeter.packages.${pkgs.stdenv.hostPlatform.system}.default;
      passwordless-sync-users = [ "${username}" ];
      settings = {
        sync = {
          enable = true;
          user = "${username}";
          wallpaper = true;
        };
      };
    };

    services.displayManager.sessionPackages = [
      inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    services.greetd.settings.default_session.command =
      "${pkgs.coreutils}/bin/env "
      + "XDG_DATA_DIRS=${config.services.displayManager.sessionData.desktops}/share "
      + "${config.services.displayManager.noctalia-greeter.package}/bin/noctalia-greeter-session";

    # Desktop system packages
    environment.systemPackages = with pkgs; [
      alsa-utils
      ffmpeg-full
      gvfs
      polkit
      v4l-utils
      xwayland-satellite
    ];

    home-manager.sharedModules = [
      ./cava.nix
      ./firefox.nix
      ./gtk.nix
      ./kitty.nix
      ./noctalia.nix
      ./qt.nix
      ./services.nix
      ./umbriel.nix
      ./xdg.nix
    ];
  };
}