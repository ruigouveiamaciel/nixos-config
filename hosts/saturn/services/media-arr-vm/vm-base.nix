{
  config,
  vmName,
  hostUid,
  hostGid,
  ...
}: let
  backend = config.virtualisation.oci-containers.backend;
  backendPkg =
    if backend == "podman"
    then config.virtualisation.podman.package
    else config.virtualisation.docker.package;
in {
  imports = [
    ./bazarr.nix
    ./flaresolverr.nix
    ./flood.nix
    ./lidarr.nix
    ./prowlarr.nix
    ./qbittorrent.nix
    ./radarr.nix
    ./seerr.nix
    ./sonarr.nix
  ];

  microvm = {
    hypervisor = "qemu";
    vcpu = 4;
    mem = 8 * 1024;
    balloon = true;

    shares = [
      {
        tag = "ro-store";
        source = "/nix/store";
        mountPoint = "/nix/.ro-store";
        proto = "virtiofs";
      }
      {
        tag = "journal";
        source = "/persist/services/${vmName}/journal";
        mountPoint = "/var/log/journal";
        proto = "virtiofs";
        posixAcl = false;
        extraArgs = [
          "--translate-uid"
          "map:0:${toString hostUid}:1"
          "--translate-gid"
          "squash-guest:0:${toString hostGid}:4294967295"
          "--translate-gid"
          "host:${toString hostGid}:0:1"
        ];
      }
      {
        tag = "downloads";
        source = "/persist/forced/media/downloads";
        mountPoint = "/media/downloads";
        proto = "virtiofs";
      }
      {
        tag = "music";
        source = "/persist/forced/media/music";
        mountPoint = "/media/music";
        proto = "virtiofs";
      }
      {
        tag = "anime";
        source = "/persist/forced/media/anime";
        mountPoint = "/media/anime";
        proto = "virtiofs";
      }
      {
        tag = "tvshows";
        source = "/persist/forced/media/tvshows";
        mountPoint = "/media/tvshows";
        proto = "virtiofs";
      }
      {
        tag = "movies";
        source = "/persist/forced/media/movies";
        mountPoint = "/media/movies";
        proto = "virtiofs";
      }
    ];

    volumes = [
      {
        image = "/persist/services/${vmName}/containers.img";
        size = 64 * 1024;
        fsType = "ext4";
        mountPoint = "/var/lib/containers";
      }
    ];

    interfaces = [
      {
        type = "tap";
        id = "vm-media-arr";
        mac = "02:00:00:00:58:11";
      }
    ];
  };

  virtualisation = {
    podman.enable = true;
    oci-containers.backend = "podman";
  };

  # For debugging reasons only. Uncomment/comment when needed
  # services.openssh.enable = true;
  # users.users.root.openssh.authorizedKeys.keys = hostKeys;

  time.timeZone = "Etc/UTC";

  networking.useNetworkd = true;
  systemd = {
    network = {
      enable = true;
      networks = {
        "20-lan" = {
          matchConfig.Type = "ether";
          networkConfig = {
            Address = ["10.0.50.11/24"];
            Gateway = "10.0.50.1";
            DNS = ["10.0.50.1"];
            IPv6AcceptRA = false;
            DHCP = "no";
          };
        };
        "19-containers" = {
          matchConfig.Name = "veth* docker* podman*";
          linkConfig.Unmanaged = true;
        };
      };
    };

    services.oci-containers-image-prune = {
      description = "Remove dangling ${backend} images";
      unitConfig.RequiresMountsFor = ["/var/lib/containers"];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${backendPkg}/bin/${backend} image prune -f";
      };
    };

    timers.oci-containers-image-prune = {
      description = "Daily ${backend} image prune at midnight";
      wantedBy = ["timers.target"];
      timerConfig = {
        OnCalendar = "daily";
        Persistent = true;
      };
    };
  };

  system.stateVersion = "26.11";
}
