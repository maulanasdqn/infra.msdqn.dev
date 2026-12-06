{ lib, pkgs, ... }:
let
  nixLdLibraries = "/run/current-system/sw/share/nix-ld/lib";

  runners = {
    bonfold = {
      repository = "maulanasdqn/bonfold.com";
      extraPackages = [ ];
    };
    skyla-kernel = {
      repository = "maulanasdqn/skyla-kernel";
      extraPackages = [ pkgs.shaderc ];
    };
  };

  commonPackages = with pkgs; [
    curl
    wget
    gnused
    gnugrep
    gawk
    findutils
    diffutils
    xz
    bzip2
    zstd
    procps
    gcc
    gnumake
    pkg-config
    openssl
    unzip
    zip
    which
    file
    jq
  ];

  userName = name: "github-runner-${name}";
  workDir = name: "/var/lib/github-runner-work/${name}";

  buildRunner = name: runner: {
    enable = true;
    url = "https://github.com/${runner.repository}";
    tokenFile = "/var/lib/github-runner-${name}.token";
    name = "hostinger";
    replace = true;
    user = userName name;
    group = userName name;
    workDir = workDir name;
    extraPackages = commonPackages ++ runner.extraPackages;
    extraEnvironment = {
      NIX_LD = "${nixLdLibraries}/ld.so";
      NIX_LD_LIBRARY_PATH = nixLdLibraries;
      PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig";
    };
  };

  buildUser = name: _: {
    name = userName name;
    value = {
      isSystemUser = true;
      group = userName name;
      home = workDir name;
    };
  };

  buildGroup = name: _: {
    name = userName name;
    value = { };
  };
in
{
  users.users = lib.mapAttrs' buildUser runners;
  users.groups = lib.mapAttrs' buildGroup runners;

  systemd.tmpfiles.rules = lib.mapAttrsToList (
    name: _: "d ${workDir name} 0750 ${userName name} ${userName name} -"
  ) runners;

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      openssl
      curl
      libgcc
      glibc
      ncurses
      libxml2
      expat
      icu
    ];
  };

  services.github-runners = lib.mapAttrs buildRunner runners;
}
