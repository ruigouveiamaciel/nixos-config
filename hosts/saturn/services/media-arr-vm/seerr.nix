{
  config,
  hostUid,
  hostGid,
  vmName,
  ...
}: let
  serviceName = "seerr";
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
    image = "ghcr.io/seerr-team/seerr:latest";
    pull = "newer";
    environment = {
      TZ = config.time.timeZone;
      PORT = "5055";
    };
    ports = [
      "5055:5055/tcp"
    ];
    volumes = [
      "/var/lib/${serviceName}:/app/config"
    ];
  };

  systemd.services."podman-${serviceName}" = {
    unitConfig.RequiresMountsFor = [
      "/var/lib/containers"
      "/var/lib/${serviceName}"
    ];
  };

  networking.firewall.allowedTCPPorts = [
    5055
  ];
}
