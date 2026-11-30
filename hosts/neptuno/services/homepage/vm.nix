{
  pkgs,
  ...
}: let
  port = 8069;

  settingsYaml = pkgs.writeText "settings.yaml" ''
    title: Neptuno
    theme: dark
    color: slate
    headerStyle: clean
    hideVersion: true
    layout:
      MicroVMs:
      Network:
  '';

  # Service links point at the neptuno host (QEMU's slirp gateway,
  # 10.0.2.2 from inside this VM) as seen from a LAN browser. Adjust
  # the hostnames/ports when more services migrate here.
  servicesYaml = pkgs.writeText "services.yaml" ''
    - MicroVMs:
        - Hello World:
            href: http://neptuno:8080
            description: microvm-nix smoke test page
            icon: nginx.png

    - Network:
        - Homepage:
            href: http://neptuno:8069
            description: This dashboard, served by podman inside a MicroVM
            icon: homepage.png
        - SearXNG:
            href: http://saturn:8888
            description: Meta search engine (still on saturn)
            icon: searxng.png
  '';
in {
  # This MicroVM is the podman host: saturn's homepage.nix runs inside
  # this guest. Unlike saturn, podman runs as *root* here — the VM is
  # the security layer, so rootless podman's user/subuid/linger setup
  # (saturn's serviceId pattern) is unnecessary.
  microvm = {
    hypervisor = "qemu";
    vcpu = 2;
    # Room for podman image pulls and the homepage container.
    mem = 1024;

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
        mac = "02:00:00:00:57:02";
      }
    ];

    # Forward host port 8069 -> guest port 8069, where the homepage
    # container listens (it runs with --network=host inside the VM).
    forwardPorts = [
      {
        from = "host";
        proto = "tcp";
        host.port = port;
        guest.port = port;
      }
    ];

    # Persistent storage for podman's image/container store, replacing
    # saturn's impermanence entries, so images survive VM reboots.
    volumes = [
      {
        image = "var-lib-containers.img";
        mountPoint = "/var/lib/containers";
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

  virtualisation.oci-containers.containers.homepage = {
    autoStart = true;
    image = "ghcr.io/gethomepage/homepage:v1";
    pull = "newer";
    extraOptions = ["--network=host"];
    environment = {
      # Allow access via localhost and the hostname of the host
      # machine (add more entries as needed, comma-separated).
      HOMEPAGE_ALLOWED_HOSTS = "localhost:${toString port},neptuno:${toString port}";
      PORT = toString port;
    };
    volumes = [
      "${settingsYaml}:/app/config/settings.yaml:ro"
      "${servicesYaml}:/app/config/services.yaml:ro"
    ];
    # If the container ever needs secrets, add an environmentFiles
    # entry pointing at a file on a persistent volume (saturn uses
    # /persist/services/homepage/secrets.env).
  };

  # Get DHCP from QEMU's slirp network.
  networking.useDHCP = true;

  # The homepage container binds guest port 8069; slirp hostfwd lands
  # there, so the guest firewall must allow it.
  networking.firewall.allowedTCPPorts = [port];

  # Order the container start behind the podman store volume so that
  # pulled images are kept (RequiresMountsFor adds the ordering).
  systemd.services."podman-homepage" = {
    unitConfig.RequiresMountsFor = ["/var/lib/containers"];
  };

  # The host module sets networking.hostName to the VM name
  # ("homepage") by default.

  system.stateVersion = "26.05";
}
