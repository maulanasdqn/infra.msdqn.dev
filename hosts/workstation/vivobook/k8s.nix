# A three-node RKE2 cluster for practice, in microvm.nix VMs on this laptop.
# See README.md, "Kubernetes lab".
{
  lib,
  pkgs,
  sshKeys,
  ...
}:
let
  bridge = "br-k8s";
  subnet = "10.77.0";
  shared = "/var/lib/microvms/k8s-shared";
  server = "${subnet}.11";

  nodes = {
    k8s-cp1 = {
      ip = server;
      role = "server";
      vcpu = 4;
      mem = 8192;
    };
    k8s-w1 = {
      ip = "${subnet}.12";
      role = "agent";
      vcpu = 4;
      mem = 6144;
    };
    k8s-w2 = {
      ip = "${subnet}.13";
      role = "agent";
      vcpu = 4;
      mem = 6144;
    };
  };

  octet = ip: lib.last (lib.splitString "." ip);
  mac = ip: "02:00:0a:4d:00:${lib.fixedWidthString 2 "0" (lib.toHexString (lib.toInt (octet ip)))}";

  guest =
    name: node:
    { ... }:
    {
      system.stateVersion = "27.05";
      networking.hostName = name;
      # A stable machine-id: the root filesystem is a fresh tmpfs at every boot.
      environment.etc."machine-id".text = builtins.substring 0 32 (builtins.hashString "sha256" name) + "\n";

      microvm = {
        hypervisor = "qemu";
        inherit (node) vcpu mem;
        interfaces = [
          {
            type = "tap";
            id = "vm-${name}";
            mac = mac node.ip;
          }
        ];
        shares = [
          {
            proto = "virtiofs";
            tag = "ro-store";
            source = "/nix/store";
            mountPoint = "/nix/.ro-store";
          }
          {
            proto = "virtiofs";
            tag = "k8s-shared";
            source = shared;
            mountPoint = "/k8s";
          }
        ];
        volumes = [
          {
            image = "var.img";
            mountPoint = "/var";
            size = 40960;
          }
          {
            # The node password RKE2 joins with lives here; losing it locks the node out.
            image = "etc-rancher.img";
            mountPoint = "/etc/rancher";
            size = 256;
          }
        ];
      };

      systemd.network.enable = true;
      networking.useNetworkd = true;
      systemd.network.networks."10-lan" = {
        # By MAC, not by type: the CNI's veth interfaces are ethernet too.
        matchConfig.MACAddress = mac node.ip;
        address = [ "${node.ip}/24" ];
        gateway = [ "${subnet}.1" ];
        dns = [
          "1.1.1.1"
          "8.8.8.8"
        ];
      };

      # RKE2 needs many ports between the nodes; the lab is only reachable from the host.
      networking.firewall.enable = false;

      services.openssh = {
        enable = true;
        settings.PasswordAuthentication = false;
      };
      users.users.root.openssh.authorizedKeys.keys = sshKeys;

      services.rke2 = {
        enable = true;
        inherit (node) role;
        tokenFile = "/k8s/token";
        nodeIP = node.ip;
      }
      // (
        if node.role == "server" then
          {
            extraFlags = [
              "--tls-san=${server}"
              "--write-kubeconfig=/k8s/kubeconfig"
              "--write-kubeconfig-mode=0644"
            ];
          }
        else
          { serverAddr = "https://${server}:9345"; }
      );

      environment.systemPackages = [ pkgs.kubectl ];
    };
in
{
  networking.networkmanager.unmanaged = [
    bridge
    "interface-name:vm-k8s-*"
  ];

  systemd.network = {
    enable = true;
    netdevs."20-${bridge}".netdevConfig = {
      Kind = "bridge";
      Name = bridge;
    };
    networks."20-${bridge}" = {
      matchConfig.Name = bridge;
      address = [ "${subnet}.1/24" ];
      networkConfig.ConfigureWithoutCarrier = true;
      linkConfig.RequiredForOnline = "no";
    };
    networks."21-vm-k8s" = {
      matchConfig.Name = "vm-k8s-*";
      networkConfig.Bridge = bridge;
      linkConfig.RequiredForOnline = "no";
    };
  };

  networking.nat = {
    enable = true;
    internalInterfaces = [ bridge ];
  };
  networking.firewall.trustedInterfaces = [ bridge ];

  # Every tailnet device reaches the lab through this laptop, like the home LAN
  # through raspi. The route must be approved once in the Tailscale admin console.
  services.tailscale = {
    useRoutingFeatures = "server";
    extraSetFlags = [ "--advertise-routes=${subnet}.0/24" ];
  };

  # The join token, made once on the host and shared with every VM.
  systemd.services.k8s-token = {
    description = "Make the RKE2 join token for the Kubernetes lab";
    wantedBy = [ "multi-user.target" ];
    before = map (n: "microvm@${n}.service") (lib.attrNames nodes);
    requiredBy = map (n: "microvm-virtiofsd@${n}.service") (lib.attrNames nodes);
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      install -d -m 0755 ${shared}
      [ -s ${shared}/token ] || (umask 077; ${pkgs.openssl}/bin/openssl rand -hex 32 > ${shared}/token)
    '';
  };

  microvm.vms = lib.mapAttrs (name: node: { config = guest name node; }) nodes;
  microvm.autostart = lib.attrNames nodes;

  environment.systemPackages = with pkgs; [
    k9s
    kubernetes-helm
    (writeShellScriptBin "k8s-kubeconfig" ''
      set -e
      src=${shared}/kubeconfig
      [ -s "$src" ] || { echo "No kubeconfig yet: k8s-cp1 writes it once RKE2 is up." >&2; exit 1; }
      mkdir -p ~/.kube
      # Named vivobook-rke2 rather than RKE2's "default", so it merges with other kubeconfigs.
      sed -e 's#https://127.0.0.1:6443#https://${server}:6443#' \
        -e 's#\bdefault\b#vivobook-rke2#g' "$src" > ~/.kube/config
      chmod 600 ~/.kube/config
      echo "Wrote ~/.kube/config"
    '')
  ];
}
