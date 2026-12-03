{
  config,
  hostUid,
  hostGid,
  vmName,
  ...
}: let
  serviceName = "lidarr";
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
          "guest:1000:${toString hostUid}:1"
          "--translate-gid"
          "guest:1000:${toString hostGid}:1"
        ];
      }
    ];
  };

  virtualisation.oci-containers.containers."${serviceName}" = {
    autoStart = true;
    image = "lscr.io/linuxserver/lidarr:latest";
    pull = "newer";
    environment = {
      TZ = config.time.timeZone;
      PUID = "1000";
      PGID = "1000";
    };
    ports = [
      "8686:8686/tcp"
    ];
    volumes = [
      "/var/lib/${serviceName}:/config"
      "/media/music:/data/music"
      "/media/downloads:/downloads"
    ];
  };

  systemd.services."podman-${serviceName}" = {
    unitConfig.RequiresMountsFor = [
      "/var/lib/containers"
      "/var/lib/${serviceName}"
      "/media/downloads"
      "/media/music"
    ];
  };

  networking.firewall.allowedTCPPorts = [
    8686
  ];

  system.stateVersion = "26.05";
}
