{myModulesPath, ...}: {
  imports = [
    "${myModulesPath}/profiles/essentials.nix"

    "${myModulesPath}/locales/pt-pt.nix"
    "${myModulesPath}/users/smokewow"

    "${myModulesPath}/networking/openssh.nix"
    "${myModulesPath}/networking/remote-disk-unlock.nix"
    "${myModulesPath}/security/pam-ssh-agent-auth.nix"

    "${myModulesPath}/boot/systemd-boot.nix"

    ./filesystem.nix
    ./hardware-configuration.nix

    ./services
  ];

  home-manager.users.smokewow.imports = [./home.nix];

  networking = {
    hostName = "saturn";
    hostId = "b0d87d98";
    useNetworkd = true;
  };

  systemd.network = {
    networks = {
      "10-lan" = {
        matchConfig.Name = ["enp90s0" "vm-*"];
        networkConfig = {
          Bridge = "br0";
        };
      };
      "10-lan-bridge" = {
        matchConfig.Name = "br0";
        networkConfig = {
          Address = ["10.0.50.42/24"];
          Gateway = "10.0.50.1";
          DNS = ["10.0.50.1"];
          IPv6AcceptRA = false;
        };
        linkConfig.RequiredForOnline = "routable";
      };
    };

    netdevs."br0" = {
      netdevConfig = {
        Name = "br0";
        Kind = "bridge";
      };
    };

    wait-online.enable = false;
  };

  services.openssh.listenAddresses = [
    {
      addr = "10.0.50.42";
      port = 22;
    }
  ];

  boot.initrd.systemd.network = {
    networks."10-lan" = {
      matchConfig.Name = "enp90s0";
      address = ["10.0.50.42/24"];
      routes = [
        {
          Gateway = "10.0.50.1";
          Destination = "0.0.0.0/0";
        }
      ];
      dns = ["10.0.50.1"];
      networkConfig.IPv6AcceptRA = false;
      linkConfig.RequiredForOnline = "routable";
    };

    wait-online.enable = false;
  };

  time.timeZone = "Etc/UTC";

  services.journald.settings.Journal = {
    SystemMaxUse = "2G";
    SystemKeepFree = "1G";
    MaxRetentionSec = "2592000";
  };

  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "25.11";
}
