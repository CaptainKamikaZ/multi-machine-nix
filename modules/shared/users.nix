{ pkgs, lib, username, vars, ... }:

{
  users.users.${username} = {
    isNormalUser = true;
    home = "/home/${username}";
    description = vars.fullName or username;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
      "input"
      "storage"
      "plugdev"
    ];
    shell = pkgs.fish;

    packages = [];
  };
}
