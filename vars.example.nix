{
  username = "jdoe";
  fullName = "Jane Doe";
  email = "jane@example.com";
  timeZone = "America/Chicago";
  locale = "en_US.UTF-8";

  # Host-specific toggles
  host = {
    hostname = "nix-desktop";
    gpu = "amd"; # "amd" | "nvidia" | "intel"
    monitors = [
      { name = "DP-1"; resolution = "1920x1080"; position = "0x0"; }
    ];
  };
}