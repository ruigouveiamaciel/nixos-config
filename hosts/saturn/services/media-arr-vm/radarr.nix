{
  config,
  hostUid,
  hostGid,
  vmName,
  ...
}: let
  serviceName = "radarr";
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
    image = "lscr.io/linuxserver/radarr:latest";
    pull = "newer";
    environment = {
      TZ = config.time.timeZone;
      PUID = "1000";
      PGID = "1000";
    };
    ports = [
      "7878:7878/tcp"
    ];
    volumes = [
      "/var/lib/${serviceName}:/config"
      "/media/movies:/data/movies"
      "/media/downloads:/downloads"
    ];
  };

  systemd.services."podman-${serviceName}" = {
    unitConfig.RequiresMountsFor = [
      "/var/lib/containers"
      "/var/lib/${serviceName}"
      "/media/movies"
      "/media/downloads"
    ];
  };

  networking.firewall.allowedTCPPorts = [
    7878
  ];
}
