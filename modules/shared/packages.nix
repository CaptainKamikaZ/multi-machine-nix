{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    cifs-utils
    gh
    git
    inetutils
    lshw
    neovim
    pciutils
    tailscale
    tree
    vim
    wget
  ];
  programs.fish.enable = true;
}
