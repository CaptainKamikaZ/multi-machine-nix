# additional user configuration
{ pkgs, inputs, ... }:

{
  users.users = {
    kyro = {
      isNormalUser = true;
      home = "/home/kyro";
      description = "Kyro";
      extraGroups = [ "networkmanager" "video" "audio" ];
      shell = pkgs.fish;
      initialPassword = "changeme";
      packages = with pkgs; [
        # Add Kyro-specific packages here
      ];
    };
  };
  home-manager.users.kyro = {
    home.username = "kyro";
    home.homeDirectory = "/home/kyro";
    home.stateVersion = "26.05";

    imports = [
      "${inputs.self}/modules/home/default.nix"
    ];
  };
}