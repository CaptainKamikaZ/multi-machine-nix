{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    cifs-utils
    gh
    git
    inetutils
    lshw
    neovim
    openssl
    pciutils
    tailscale
    tree
    vim
    wget
  ];
  programs.fish.enable = true;
}
