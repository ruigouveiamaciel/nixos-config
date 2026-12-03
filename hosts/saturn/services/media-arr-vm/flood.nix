{
  config,
  hostUid,
  hostGid,
  vmName,
  ...
}: let
  serviceName = "flood";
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
    image = "ghcr.io/jesec/flood:latest";
    pull = "newer";
    environment = {
      TZ = config.time.timeZone;
    };
    user = "1000:1000";
    ports = [
      "1337:3000/tcp"
    ];
    volumes = [
      "/var/lib/${serviceName}:/home/download/.local/share/flood"
    ];
  };

  systemd.services."podman-${serviceName}" = {
    after = [ "podman-qbittorrent.service" ];
    requires = [ "podman-qbittorrent.service" ];
    unitConfig.RequiresMountsFor = [
      "/var/lib/containers"
      "/var/lib/${serviceName}"
    ];
  };

  networking.firewall.allowedTCPPorts = [
    1337
  ];
}
