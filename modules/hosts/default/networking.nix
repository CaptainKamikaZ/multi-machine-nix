{ vars, ... }:

{
  networking = {
    hostName = vars.host.hostname;
    networkmanager.enable = true;
  };
}
