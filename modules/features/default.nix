# modules/features/default.nix
{ lib, ... }:

{
  imports = [
    ./obs.nix
    ./audiotools.nix
    ./education.nix
    ./gaming.nix
    ./networktools.nix
    ./printing.nix
    ./desktop/default.nix
    ./desktopApps/default.nix
    ./study.nix
    ./virtualization.nix
  ];

  options.features = {
    obs.enable = lib.mkEnableOption "OBS Studio and plugins";
    audiotools.enable = lib.mkEnableOption "Audio tools";
    education.enable = lib.mkEnableOption "Education tools";
    gaming.enable = lib.mkEnableOption "Gaming applications";
    networktools.enable = lib.mkEnableOption "Enable a comprehensive suite of network diagnostic and analysis tools";
    printing.enable = lib.mkEnableOption "Printing support";
    desktop.enable = lib.mkEnableOption "Noctalia Greeter, Noctalia, and Umbriel";
    desktopApps.enable = lib.mkEnableOption "Heavy desktop GUI applications (VS Code, LibreOffice, GIMP, etc.)";
    study.enable = lib.mkEnableOption "Study tools";
    virtualization.enable = lib.mkEnableOption "Virtualization tools";
  };
}
