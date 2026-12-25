{
  # Default to systemd-boot for UEFI systems.
  # For legacy BIOS or GRUB setups, disable systemd-boot and enable GRUB instead.
  boot.loader.systemd-boot.enable = true;

  boot.loader.efi = {
    canTouchEfiVariables = true;
    efiSysMountPoint = "/boot";
  };

  boot.loader.grub = {
    enable = false;
    efiSupport = true;
    device = "nodev";
    configurationLimit = 10;
    useOSProber = true;
  };
}
