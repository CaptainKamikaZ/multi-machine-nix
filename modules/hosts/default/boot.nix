{ lib, vars, ... }:

let
  bootCfg = vars.host.boot or {};
  mode = lib.toLower (bootCfg.mode or "uefi");
  efiSysMountPoint = bootCfg.efiSysMountPoint or "/boot";
  grubDevice = bootCfg.grubDevice or "/dev/sda";
in
{
  assertions = [
    {
      assertion = builtins.elem mode [ "uefi" "bios" ];
      message = "Invalid vars.host.boot.mode '${mode}'. Expected \"uefi\" or \"bios\".";
    }
  ];

  boot.loader = lib.mkMerge [
    {
      grub = {
        configurationLimit = 10;
        useOSProber = true;
      };
    }

    (lib.mkIf (mode == "uefi") {
      systemd-boot.enable = true;

      efi = {
        canTouchEfiVariables = true;
        inherit efiSysMountPoint;
      };

      grub = {
        enable = false;
        efiSupport = true;
        device = "nodev";
      };
    })

    (lib.mkIf (mode == "bios") {
      systemd-boot.enable = false;

      grub = {
        enable = true;
        efiSupport = false;
        device = grubDevice;
      };
    })
  ];
}
