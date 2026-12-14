{ config, pkgs, inputs, username, ... }:

{

  imports = [
    ./bash.nix
    ./btop.nix
    ./fastfetch.nix
    ./fish.nix
    #./git.nix
    ./packages.nix
    ./tmux.nix
    ./xdg.nix
    ./zathura.nix
  ];

}
