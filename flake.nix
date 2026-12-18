{
  description = "nix-anywhere: unified Nix configuration for All (NixOS, macOS, Cloud VPS)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.11";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager-stable = {
      url = "github:nix-community/home-manager/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    determinate = {
      url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim-stable = {
      url = "github:nix-community/nixvim/nixos-25.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    devenv = {
      url = "github:cachix/devenv";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };

    flake-parts.url = "github:hercules-ci/flake-parts";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    clan-core = {
      url = "https://git.clan.lol/clan/clan-core/archive/main.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    claude-code = {
      url = "github:sadjow/claude-code-nix";
    };

    nix-on-droid = {
      url = "github:maulanasdqn/nix-on-droid/master";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager-stable";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hermes-agent = {
      url = "github:NousResearch/hermes-agent/22063fc099ec9ad8357d7f8f6e6248a0400680d3";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nix-darwin,
      clan-core,
      hermes-agent,
      ...
    }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;

      defaultConfig = import ./config.nix;
      localConfigPath = ./config.local.nix;
      config =
        if builtins.pathExists localConfigPath then
          defaultConfig // (import localConfigPath)
        else
          defaultConfig;

      inherit (import ./lib { inherit inputs config; })
        mkDarwin
        mkWorkstation
        mkHandheld
        mkServer
        mkWsl
        mkPhone
        mkPhoneHome
        ;

      isDarwin =
        system:
        builtins.elem system [
          "x86_64-darwin"
          "aarch64-darwin"
        ];

      clan = clan-core.lib.clan {
        inherit self;
        meta.name = "msdqn";
        meta.domain = "msdqn.dev";

        inventory = {
          machines.macmini-mrscraper.machineClass = "darwin";
          machines.macbook-mrscraper.machineClass = "darwin";
          machines.beast.machineClass = "darwin";
        };

        machines = {
          macmini-mrscraper = mkDarwin { host = ./hosts/darwin/macmini-mrscraper; };
          macbook-mrscraper = mkDarwin { host = ./hosts/darwin/macbook-mrscraper; };
          beast = mkDarwin { host = ./hosts/darwin/beast; };

          ${config.workstationVivobookHostname} = mkWorkstation {
            host = ./hosts/workstation/vivobook;
            username = config.workstationVivobookUsername;
            enableTilingWM = config.workstationVivobookEnableTilingWM;
            modules = [ inputs.microvm.nixosModules.host ];
          };

          ${config.workstationPcHostname} = mkWorkstation {
            host = ./hosts/workstation/pc;
            username = config.workstationPcUsername;
            enableTilingWM = config.workstationPcEnableTilingWM;
          };

          legion-go-s = mkHandheld {
            host = ./hosts/workstation/legion-go-s;
            username = "deck";
            targetHost = "deck@legion-go-s";
          };

          hostinger = mkServer {
            host = ./hosts/vps/hostinger;
            username = "root";
            hostArgs = {
              hostname = config.vpsHostingerHostname;
              ipAddress = config.vpsHostingerIP;
              gateway = config.vpsHostingerGateway;
            };
            modules = [ hermes-agent.nixosModules.default ];
            targetHost = config.vpsHostingerIP;
          };

          digitalocean = mkServer {
            host = ./hosts/vps/digitalocean;
            username = config.vpsDigitalOceanUsername;
            hostArgs.hostname = config.vpsDigitalOceanHostname;
            home = ./modules/home/nixos-server.nix;
          };

          raspi = mkServer {
            host = ./hosts/raspi;
            system = "aarch64-linux";
            username = "ms";
            home = ./modules/home/nixos-raspi.nix;
            targetHost = "ms@raspi.local";
          };
        };
      };
    in
    {

      inherit (clan.config) darwinConfigurations clanInternals;
      clan = clan.config;

      nixosConfigurations = clan.config.nixosConfigurations // {
        wsl = mkWsl {
          host = ./hosts/wsl;
          username = config.wslUsername;
        };
      };

      nixOnDroidConfigurations = {
        honor = mkPhone ./hosts/android/honor;
        poco-m4-pro = mkPhone ./hosts/android/phone;
        redmi-note-10-pro = mkPhone ./hosts/android/phone;
      };

      homeConfigurations.poco-f3 = mkPhoneHome ./hosts/android/poco-f3;

      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          iosRuntime = builtins.getEnv "IOS_RUNTIME_ROOT";
          pocoModules = import ./hosts/android/poco-f3/modules {
            inherit pkgs;
            iosRuntime = if iosRuntime == "" then null else iosRuntime;
          };
        in
        {
          poco-f3-nixbind = pocoModules.nixbind;
          poco-f3-hardening = pocoModules.hardening;
          poco-f3-adblock = pocoModules.adblock;
          poco-f3-nixenter = pocoModules.nixenter;
          poco-f3-sshd = pocoModules.sshd;
          poco-f3-stealth = pocoModules.stealth;
          poco-f3-modules = pocoModules.all;
        }
        // nixpkgs.lib.optionalAttrs (pocoModules.iossounds != null) {
          poco-f3-iossounds = pocoModules.iossounds;
        }
      );

      apps = forAllSystems (system: {
        poco-f3-deploy = {
          type = "app";
          program = "${
            nixpkgs.legacyPackages.${system}.writeShellApplication {
              name = "poco-f3-deploy";
              runtimeInputs = [ nixpkgs.legacyPackages.${system}.android-tools ];
              text = builtins.readFile ./hosts/android/poco-f3/modules/deploy.sh;
            }
          }/bin/poco-f3-deploy";
        };

        poco-f3-hm-deploy = {
          type = "app";
          program = "${
            nixpkgs.legacyPackages.${system}.writeShellApplication {
              name = "poco-f3-hm-deploy";
              runtimeInputs = [ nixpkgs.legacyPackages.${system}.android-tools ];
              text = builtins.readFile ./hosts/android/poco-f3/hm-deploy.sh;
            }
          }/bin/poco-f3-hm-deploy";
        };
      });

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              (writeShellApplication {
                name = "rebuild";
                runtimeInputs = if isDarwin system then [ nix-darwin.packages.${system}.darwin-rebuild ] else [ ];
                text =
                  if isDarwin system then
                    ''
                      echo "Rebuilding nix-darwin configuration..."
                      sudo darwin-rebuild switch --flake .
                      echo "Done!"
                    ''
                  else
                    ''
                      echo "Rebuilding NixOS configuration..."
                      sudo nixos-rebuild switch --flake .
                      echo "Done!"
                    '';
              })
              just
              nixfmt
              clan-core.packages.${system}.clan-cli
            ];
          };
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
