{
  description = "NixOS configuration with Noctalia and Umbriel";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    wrapper-modules.url = "github:birdeehub/nix-wrapper-modules";
    wrapper-modules.inputs.nixpkgs.follows = "nixpkgs";

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    umbriel = {
      url = "github:noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    import-tree.url = "github:vic/import-tree";
    flake-parts.url = "github:hercules-ci/flake-parts";

    # Host-specific variables decoupled from this repo.
    # Defaults to an empty local sub-flake so the input exists in flake.lock,
    # but nixosConfigurations throws if `hostVars.vars` is missing.
    # Override at rebuild/eval time with: --override-input hostVars path:/etc/nixos
    hostVars.url = "path:./default-vars";
  };

  outputs = inputs@{ self, nixpkgs, flake-parts, hostVars, ... }:
    flake-parts.lib.mkFlake { inherit self inputs; } {

      systems = [ "x86_64-linux" ];

      flake = {

        nixosConfigurations =
          let
            vars =
              if hostVars ? vars then
                hostVars.vars
              else
                throw "hostVars input does not expose `vars`; pass --override-input hostVars path:/etc/nixos";

            username = vars.username;
            customHostName = vars.host.hostname or "default";

            mkHost = hostName: path: nixpkgs.lib.nixosSystem {
              system = "x86_64-linux";
              specialArgs = { inherit inputs self username vars; };
              modules = [
                path
                inputs.home-manager.nixosModules.home-manager
                inputs.noctalia-greeter.nixosModules.default

                {
                  nixpkgs.config.allowUnfree = true;

                  home-manager = {
                    useGlobalPkgs = true;
                    useUserPackages = true;
                    backupFileExtension = "backup";
                    overwriteBackup = true;
                    extraSpecialArgs = { inherit inputs self username vars; device = hostName; };

                    users.${username} = { ... }: {
                      _module.args.device = hostName;

                      home.username = username;
                      home.homeDirectory = "/home/${username}";
                      home.stateVersion = vars.stateVersion or "25.11";

                      imports = [
                        ./modules/home/default.nix
                        ./modules/home/git.nix
                      ];
                    };
                  };
                }
              ];
            };

            baseHosts = {
              hp-laptop = mkHost "hp-laptop" ./modules/hosts/laptop;
              desktop   = mkHost "desktop"   ./modules/hosts/desktop;
              thinkpad  = mkHost "thinkpad"  ./modules/hosts/thinkpad;
              predator  = mkHost "predator"  ./modules/hosts/predator;
              default   = mkHost "default"   ./modules/hosts/default;
            };
          in
          baseHosts
          // nixpkgs.lib.optionalAttrs (!(baseHosts ? ${customHostName})) {
            ${customHostName} = mkHost customHostName ./modules/hosts/default;
          };
      };
    };
}
