{
  username = "jdoe";
  fullName = "Jane Doe";
  email = "jane@example.com";
  timeZone = "America/Chicago";
  locale = "en_US.UTF-8";
  stateVersion = "26.05"; # Release you originally installed (e.g. "25.11" or "26.05")

  # Host-specific settings (used by the generic `default` host target)
  host = {
    hostname = "nix-desktop";
    gpu = "amd"; # "amd" | "nvidia" | "intel"

    # Optional Umbriel monitor layout; leave [] to auto-detect.
    # Example:
    # monitors = [
    #   {
    #     name = "DP-1";
    #     mode = "1920x1080@60.000";
    #     scale = 1.0;
    #     transform = "normal";
    #     position = [ 0 0 ];
    #   }
    # ];
    monitors = [];
  };
}
