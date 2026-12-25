{ config, pkgs, inputs, username, ... }:

{

  imports = [
    ./bash.nix
    ./btop.nix
    ./fastfetch.nix
    ./fish.nix
    # ./git.nix is imported from flake.nix for the primary user only so
    # additional host users (e.g. predator's kyro) do not inherit vars identity.
    ./packages.nix
    ./tmux.nix
    ./xdg.nix
    ./zathura.nix
  ];

}
