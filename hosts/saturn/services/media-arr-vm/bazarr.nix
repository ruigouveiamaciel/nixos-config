{
  config,
  hostUid,
  hostGid,
  vmName,
  ...
}: let
  serviceName = "bazarr";
in {
  microvm = {
    shares = [
      {
        tag = serviceName;
        source = "/persist/services/${vmName}/${serviceName}";
        mountPoint = "/var/lib/${serviceName}";
        proto = "virtiofs";
        posixAcl = false;
        extraArgs = [
          "--translate-uid"
          "map:1000:${toString hostUid}:1"
          "--translate-gid"
          "map:1000:${toString hostGid}:1"
        ];
      }
    ];
  };

  virtualisation.oci-containers.containers."${serviceName}" = {
    autoStart = true;
    image = "lscr.io/linuxserver/bazarr:latest";
    pull = "newer";
    environment = {
      TZ = config.time.timeZone;
      PUID = "1000";
      PGID = "1000";
    };
    ports = [
      "6767:6767/tcp"
    ];
    volumes = [
      "/var/lib/${serviceName}:/config"
      "/media/tvshows:/data/tvshows"
      "/media/anime:/data/anime"
      "/media/movies:/data/movies"
      "/media/downloads:/downloads"
    ];
  };

  systemd.services."podman-${serviceName}" = {
    unitConfig.RequiresMountsFor = [
      "/var/lib/containers"
      "/var/lib/${serviceName}"
      "/media/tvshows"
      "/media/anime"
      "/media/movies"
      "/media/downloads"
    ];
  };

  networking.firewall.allowedTCPPorts = [
    6767
  ];
}
