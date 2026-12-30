# modules/features/desktop/noctalia.nix
{ config, pkgs, lib, inputs, ... }:

{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  programs.noctalia = {
    enable = true;
    settings = {
      theme = {
        mode = "dark";
        templates = {
          enable_builtin_templates = true;
        };
      };

      wallpaper = {
        enabled = true;
        #default.path = "~/Nextcloud/Photos/Backgrounds/wallpapers/";
      };

      shell = {
        umbriel_overview_type_to_launch_enabled = true;
      };
    };
  };

  programs.btop.settings.color_theme = "noctalia";
}
