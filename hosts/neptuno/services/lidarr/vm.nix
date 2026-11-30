{
  config,
  pkgs,
  ...
}: let
  serviceName = "lidarr";
  port = 8686;
in {
  # Lidarr (music automation) inside a MicroVM. This VM is the podman
  # host: saturn's lidarr.nix runs inside this guest, with podman as
  # root (the VM is the security layer, so saturn's rootless podman
  # user/subuid/linger setup is unnecessary) and impermanence replaced
  # by microvm volumes.
  microvm = {
    hypervisor = "qemu";
    vcpu = 2;
    # Lidarr is a heavier .NET app; room for podman image pulls too.
    mem = 2048;

    # Share the host's /nix/store read-only via 9p instead of packing
    # the whole closure into a store disk image (qemu supports 9p).
    shares = [
      {
        tag = "ro-store";
        source = "/nix/store";
        mountPoint = "/nix/.ro-store";
        proto = "9p";
      }
    ];

    # QEMU user-mode networking (slirp): no bridges/taps needed on the
    # host. The guest gets its IP (10.0.2.15) from QEMU's built-in DHCP.
    interfaces = [
      {
        type = "user";
        id = "qemu";
        mac = "02:00:00:00:57:03";
      }
    ];

    # Forward host port 8686 -> guest port 8686, where the container
    # publishes Lidarr's web UI.
    forwardPorts = [
      {
        from = "host";
        proto = "tcp";
        host.port = port;
        guest.port = port;
      }
    ];

    # Persistent storage: podman's image/container store plus
    # Lidarr's own /config, so both survive VM reboots.
    volumes = [
      {
        image = "var-lib-containers.img";
        mountPoint = "/var/lib/containers";
        size = 4096; # MiB
      }
      {
        image = "var-lib-${serviceName}.img";
        mountPoint = "/var/lib/${serviceName}";
        size = 4096; # MiB
      }
    ];
  };

  # Podman runs inside this VM. Mirrors saturn's services/default.nix.
  virtualisation = {
    podman = {
      enable = true;
      dockerCompat = true;
    };
    oci-containers.backend = "podman";
  };

  virtualisation.oci-containers.containers."${serviceName}" = {
    autoStart = true;
    image = "lscr.io/linuxserver/lidarr:latest";
    pull = "newer";
    podman.sdnotify = "conmon";
    environment = {
      TZ = config.time.timeZone;
      # linuxserver images run their app as an internal user with
      # these IDs. Inside a VM there is nothing to match against, so
      # keep the image defaults (911) instead of saturn's serviceId.
    };
    ports = [
      "${toString port}:${toString port}/tcp"
    ];
    volumes = [
      "/var/lib/${serviceName}:/config"
      # Saturn also mounts its music library and downloads here
      # (/persist/forced/media/...). Neptuno has no media store, so
      # leave those out for now and add a microvm share or volume
      # when the real migration happens.
    ];
  };

  time.timeZone = "Etc/UTC";

  # Get DHCP from QEMU's slirp network.
  networking.useDHCP = true;

  # The container publishes on guest port 8686; slirp hostfwd lands
  # there, so the guest firewall must allow it.
  networking.firewall.allowedTCPPorts = [port];

  # Order the container start behind the volume mounts so pulled
  # images and the config volume are ready (RequiresMountsFor adds
  # the ordering).
  systemd.services."podman-${serviceName}" = {
    unitConfig.RequiresMountsFor = [
      "/var/lib/containers"
      "/var/lib/${serviceName}"
    ];
  };

  # The host module sets networking.hostName to the VM name
  # ("lidarr") by default.

  system.stateVersion = "26.05";
}
