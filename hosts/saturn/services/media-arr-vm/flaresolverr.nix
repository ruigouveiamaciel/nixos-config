{
  config,
  ...
}: let
  serviceName = "flaresolverr";
in {
  virtualisation.oci-containers.containers."${serviceName}" = {
    autoStart = true;
    image = "docker.io/flaresolverr/flaresolverr:latest";
    pull = "newer";
    environment = {
      TZ = config.time.timeZone;
    };
    ports = [
      "8191:8191/tcp"
    ];
  };

  systemd.services."podman-${serviceName}" = {
    unitConfig.RequiresMountsFor = [
      "/var/lib/containers"
    ];
  };

  networking.firewall.allowedTCPPorts = [
    8191
  ];
}
