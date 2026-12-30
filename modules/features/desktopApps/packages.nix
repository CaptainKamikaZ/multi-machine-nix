{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # GUI apps
    audacity
    brave
    filezilla
    gimp
    libreoffice
    nextcloud-client
    obsidian
    thunderbird
    vesktop
    vlc

    # KDE packages
    kdePackages.kate
    kdePackages.kdenlive
  ];
}
