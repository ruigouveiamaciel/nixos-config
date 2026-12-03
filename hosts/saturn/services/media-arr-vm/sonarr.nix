{
  config,
  hostUid,
  hostGid,
  vmName,
  ...
}: let
  serviceName = "sonarr";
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
    image = "lscr.io/linuxserver/sonarr:latest";
    pull = "newer";
    environment = {
      TZ = config.time.timeZone;
      PUID = "1000";
      PGID = "1000";
    };
    ports = [
      "8989:8989/tcp"
    ];
    volumes = [
      "/var/lib/${serviceName}:/config"
      "/media/tvshows:/data/tvshows"
      "/media/anime:/data/anime"
      "/media/downloads:/downloads"
    ];
  };

  systemd.services."podman-${serviceName}" = {
    unitConfig.RequiresMountsFor = [
      "/var/lib/containers"
      "/var/lib/${serviceName}"
      "/media/tvshows"
      "/media/anime"
      "/media/downloads"
    ];
  };

  networking.firewall.allowedTCPPorts = [
    8989
  ];
}
