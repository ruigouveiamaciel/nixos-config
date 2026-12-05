{
  hostUid,
  hostGid,
  vmName,
  ...
}: let
  serviceName = "jellyfin";
in {
  microvm = {
    shares = [
      {
        tag = serviceName;
        source = "/persist/services/${vmName}/${serviceName}/config";
        mountPoint = "/var/lib/${serviceName}/config";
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
    volumes = [
      {
        image = "/persist/services/${vmName}/${serviceName}/cache.img";
        size = 64 * 1024;
        fsType = "ext4";
        mountPoint = "/var/lib/${serviceName}/cache";
      }
    ];
  };

  virtualisation.oci-containers.containers."${serviceName}" = {
    autoStart = true;
    image = "docker.io/jellyfin/jellyfin:12";
    pull = "newer";
    extraOptions = [
      "--device=/dev/dri:/dev/dri"
    ];
    ports = [
      "8096:8096/tcp"
    ];
    volumes = [
      "/var/lib/${serviceName}/config:/config"
      "/var/lib/${serviceName}/cache:/cache"
      "/media/movies:/data/movies:ro"
      "/media/tvshows:/data/tvshows:ro"
      "/media/anime:/data/anime:ro"
      "/media/test:/data/test:ro"
      "/media/personal:/data/personal:ro"
    ];
  };

  systemd.services."podman-${serviceName}" = {
    unitConfig.RequiresMountsFor = [
      "/var/lib/containers"
      "/var/lib/${serviceName}/config"
      "/var/lib/${serviceName}/cache"
      "/media/tvshows"
      "/media/anime"
      "/media/movies"
      "/media/test"
      "/media/personal"
    ];
  };

  networking.firewall.allowedTCPPorts = [
    8096
  ];
}
