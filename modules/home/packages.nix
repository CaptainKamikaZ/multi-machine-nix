{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # CLI tools
    htop
    lsd
    lm_sensors
  ];
}
