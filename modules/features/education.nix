{ config, lib, pkgs, ... }:

{
  config = lib.mkIf config.features.education.enable {
    environment.systemPackages = with pkgs; [
      gcompris
      tuxpaint
      luanti
      kdePackages.step
      kdePackages.kalzium
    ];
  };
}