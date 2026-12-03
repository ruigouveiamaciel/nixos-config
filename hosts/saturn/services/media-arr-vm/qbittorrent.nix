{
  config,
  hostUid,
  hostGid,
  vmName,
  ...
}: let
  serviceName = "qbittorrent";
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
    image = "lscr.io/linuxserver/qbittorrent:latest";
    pull = "newer";
    environment = {
      TZ = config.time.timeZone;
      PUID = "1000";
      PGID = "1000";
      WEBUI_PORT = "1338";
      TORRENTING_PORT = "6881";
    };
    ports = [
      "1338:1338/tcp"
      "6881:6881/tcp"
      "6881:6881/udp"
    ];
    volumes = [
      "/var/lib/${serviceName}:/config"
      "/media/downloads:/downloads"
    ];
  };

  systemd.services."podman-${serviceName}" = {
    unitConfig.RequiresMountsFor = [
      "/var/lib/containers"
      "/var/lib/${serviceName}"
      "/media/downloads"
    ];
  };

  networking.firewall.allowedTCPPorts = [
    1338
    6881
  ];
  networking.firewall.allowedUDPPorts = [
    6881
  ];
}
