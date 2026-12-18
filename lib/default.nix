{ inputs, config }:
let
  inherit (inputs)
    nixpkgs
    nixpkgs-stable
    home-manager
    determinate
    nix-homebrew
    homebrew-core
    homebrew-cask
    nix-on-droid
    nixos-wsl
    nixvim
    nixvim-stable
    claude-code
    clan-core
    sops-nix
    ;
  inherit (nixpkgs) lib;

  args = {
    inherit
      nixvim
      claude-code
      clan-core
      sops-nix
      ;
    inherit (config)
      sshKeys
      acmeEmail
      enableLaravel
      enableRust
      enableVolta
      enableGolang
      ;
    secretsFile = ../secrets/secrets.yaml;
  };

  withHomeManager = module: extraSpecialArgs: [
    module
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        inherit extraSpecialArgs;
        backupFileExtension = "backup";
      };
    }
  ];

  mkNixos =
    {
      host,
      machineArgs,
      system ? "x86_64-linux",
      modules ? [ ],
      homeManager ? true,
      home ? [ ],
      targetHost ? null,
    }:
    {
      nixpkgs.hostPlatform = system;
      clan.core.settings.state-version.enable = false;
      imports = [
        host
      ]
      ++ modules
      ++ lib.optionals homeManager (withHomeManager home-manager.nixosModules.home-manager machineArgs)
      ++ home
      ++ [
        (
          {
            _module.args = machineArgs;
          }
          // lib.optionalAttrs (targetHost != null) {
            clan.core.networking.targetHost = targetHost;
          }
        )
      ];
    };
in
{
  mkDarwin =
    {
      host,
      aggressive ? true,
    }:
    let
      machineArgs = args // {
        username = config.darwinUsername;
        inherit nixpkgs-stable;
        enableAggressiveTweaks = aggressive;
      };
    in
    {
      nixpkgs.hostPlatform = "aarch64-darwin";
      imports = [
        determinate.darwinModules.default
      ]
      ++ withHomeManager home-manager.darwinModules.home-manager machineArgs
      ++ [
        nix-homebrew.darwinModules.nix-homebrew
        {
          nix-homebrew = {
            enable = true;
            enableRosetta = true;
            user = config.darwinUsername;
            autoMigrate = false;
            mutableTaps = false;
            taps = {
              "homebrew/homebrew-core" = homebrew-core;
              "homebrew/homebrew-cask" = homebrew-cask;
            };
          };
        }
        ../modules/nix.nix
        ../modules/darwin
        ../modules/home/darwin.nix
        host
        {
          _module.args = machineArgs;
          clan.core.networking.targetHost = "ms@localhost";
        }
      ];
    };

  mkWorkstation =
    {
      host,
      username,
      enableTilingWM,
      modules ? [ ],
    }:
    mkNixos {
      inherit host modules;
      machineArgs = args // {
        inherit username enableTilingWM;
      };
      home = [ ../modules/home/nixos.nix ];
    };

  mkHandheld =
    {
      host,
      username,
      targetHost,
    }:
    mkNixos {
      inherit host targetHost;
      machineArgs = args // {
        inherit username;
        enableLaravel = false;
      };
    };

  mkServer =
    {
      host,
      username,
      system ? "x86_64-linux",
      hostArgs ? { },
      modules ? [ ],
      home ? null,
      targetHost ? null,
    }:
    mkNixos {
      inherit
        host
        system
        modules
        targetHost
        ;
      machineArgs =
        args
        // {
          inherit username;
          enableLaravel = false;
        }
        // hostArgs;
      homeManager = home != null;
      home = lib.optional (home != null) home;
    };

  mkWsl =
    { host, username }:
    let
      machineArgs = args // {
        inherit username;
        enableTilingWM = false;
      };
    in
    nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = machineArgs;
      modules = [
        nixos-wsl.nixosModules.default
        host
      ]
      ++ withHomeManager home-manager.nixosModules.home-manager machineArgs
      ++ [ ../modules/home/wsl.nix ];
    };

  mkPhone =
    host:
    nix-on-droid.lib.nixOnDroidConfiguration {
      pkgs = import nixpkgs-stable {
        system = "aarch64-linux";
        overlays = [ nix-on-droid.overlays.default ];
        config.allowUnfree = true;
      };
      extraSpecialArgs = args // {
        nixvim = nixvim-stable;
        nixpkgs = nixpkgs-stable;
      };
      modules = [ host ];
    };

  mkPhoneHome =
    host:
    home-manager.lib.homeManagerConfiguration {
      pkgs = import nixpkgs {
        system = "aarch64-linux";
        config.allowUnfree = true;
      };
      extraSpecialArgs = args // {
        enableLaravel = false;
        enableVolta = false;
      };
      modules = [ host ];
    };
}
