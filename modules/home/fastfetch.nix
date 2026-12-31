{ ... }:

let
  divider = "────────────────────────────────────────";
in
{
  programs.fastfetch = {
    enable = true;

    settings = {
      "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";

      # Compact NixOS logo (~14x7) so fastfetch fits in smaller terminal windows.
      # Tip: if block glyphs ever look rough in a non-Nerd font (e.g. SSH/TTY),
      # replace `type = "small";` with `source = "nixos_old_small";`.
      logo = {
        type = "small";
        padding = {
          top = 4;
          left = 1;
          right = 3;
        };
      };

      display = {
        separator = "  ";
        size = {
          ndigits = 1;
        };
        bar = {
          width = 6;
          char = {
            elapsed = "■";
            total = "─";
          };
          border = {
            left = "";
            right = "";
          };
        };
        percent = {
          type = [ "bar" ];
        };
      };

      modules = [
        # --- HEADER ---
        {
          type = "title";
          format = "{#bright_black}╭─ {#magenta}{user-name}{#bright_black}@{#blue}{host-name}{#}";
        }
        {
          type = "custom";
          format = "{#bright_black}├${divider}{#}";
        }

        # --- SYSTEM ---
        {
          type = "os";
          key = "{#bright_black}│ {#cyan}❄  {#}os    ";
          format = "{pretty-name}";
        }
        {
          type = "kernel";
          key = "{#bright_black}│ {#cyan}  {#}kernel";
          format = "{release}";
        }
        {
          type = "uptime";
          key = "{#bright_black}│ {#cyan}  {#}uptime";
          format = "{?days}{days}d {?}{?hours}{hours}h {?}{minutes}m";
        }
        {
          type = "packages";
          key = "{#bright_black}│ {#cyan}  {#}pkgs  ";
          format = "{all}";
        }

        # --- DESKTOP ---
        {
          type = "custom";
          format = "{#bright_black}├${divider}{#}";
        }
        {
          type = "wm";
          key = "{#bright_black}│ {#blue}  {#}wm    ";
          format = "{pretty-name}";
        }
        {
          type = "terminal";
          key = "{#bright_black}│ {#blue}  {#}term  ";
          format = "{pretty-name}";
        }
        {
          type = "shell";
          key = "{#bright_black}│ {#blue}  {#}shell ";
          format = "{pretty-name}";
        }

        # --- HARDWARE ---
        {
          type = "custom";
          format = "{#bright_black}├${divider}{#}";
        }
        {
          type = "cpu";
          key = "{#bright_black}│ {#magenta}  {#}cpu   ";
          format = "{name}";
        }
        {
          type = "gpu";
          key = "{#bright_black}│ {#magenta}  {#}gpu   ";
          format = "{name}";
        }
        {
          type = "memory";
          key = "{#bright_black}│ {#magenta}  {#}ram   ";
          format = "{percentage-bar} {used} / {total}";
        }
        {
          type = "disk";
          key = "{#bright_black}│ {#magenta}  {#}disk  ";
          folders = "/";
          format = "{size-percentage-bar} {size-used} / {size-total}";
        }

        # --- FOOTER ---
        {
          type = "custom";
          format = "{#bright_black}╰${divider}{#}";
        }
        {
          type = "colors";
          paddingLeft = 2;
          symbol = "circle";
        }
      ];
    };
  };
}
