# additional user configuration
{ pkgs, ... }:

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
}