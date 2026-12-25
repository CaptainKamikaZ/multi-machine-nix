{
  username = "justin";
  fullName = "Justin Gabrielson";
  email = "justingabrielson@hotmail.com";
  timeZone = "America/Chicago";
  locale = "en_US.UTF-8";
  stateVersion = "25.11"; # Release you originally installed (e.g. "25.11" or "26.05")

  # Host-specific settings (used by the generic `default` host target)
  host = {
    hostname = "desktop";
    gpu = "nvidia"; # "amd" | "nvidia" | "intel"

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
    monitors = [
      {
        name = "DP-1";
        mode = "1600x900@59.978";
        scale = 1.0;
        transform = "270";
        position = [ 1920 700 ];
      }
      {
        name = "DP-2";
        mode = "1920x1080@60.000";
        scale = 1.0;
        transform = "normal";
        position = [ 0 1080 ];
      }
      {
        name = "DP-3";
        mode = "1920x1080@60.000";
        scale = 1.0;
        transform = "normal";
        position = [ 0 0 ];
      }
    ];
  };
}
