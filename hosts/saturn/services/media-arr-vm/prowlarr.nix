{
  config,
  hostUid,
  hostGid,
  vmName,
  ...
}: let
  serviceName = "prowlarr";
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
    image = "lscr.io/linuxserver/prowlarr:latest";
    pull = "newer";
    environment = {
      TZ = config.time.timeZone;
      PUID = "1000";
      PGID = "1000";
    };
    ports = [
      "9696:9696/tcp"
    ];
    volumes = [
      "/var/lib/${serviceName}:/config"
    ];
  };

  systemd.services."podman-${serviceName}" = {
    unitConfig.RequiresMountsFor = [
      "/var/lib/containers"
      "/var/lib/${serviceName}"
    ];
  };

  networking.firewall.allowedTCPPorts = [
    9696
  ];
}
