{
  config,
  pkgs,
  ...
}: let
  port = 80;
in {
  # Hello-world webserver inside a MicroVM. Evaluated as a standalone
  # NixOS system by microvm-nix — do not import repo modules here.
  microvm = {
    hypervisor = "qemu";
    vcpu = 1;
    mem = 256;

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
        mac = "02:00:00:00:57:01";
      }
    ];

    # Forward host port 8080 -> guest port 80.
    forwardPorts = [
      {
        from = "host";
        proto = "tcp";
        host.port = 8080;
        guest.port = port;
      }
    ];
  };

  # Get DHCP from QEMU's slirp network.
  networking.useDHCP = true;

  # Slirp hostfwd traffic arrives on the guest interface, so the guest
  # firewall must allow the forwarded port.
  networking.firewall.allowedTCPPorts = [port];

  services.nginx = {
    enable = true;
    virtualHosts."hello-world" = {
      root = pkgs.writeTextDir "index.html" ''
        <!DOCTYPE html>
        <html>
          <head>
            <meta charset="utf-8">
            <title>Hello from microvm-nix</title>
          </head>
          <body>
            <h1>Hello, world!</h1>
            <p>This page is served by nginx inside a microvm-nix MicroVM on neptuno.</p>
          </body>
        </html>
      '';
    };
  };

  # The host module sets networking.hostName to the VM name
  # ("hello-world") by default.

  system.stateVersion = "26.05";
}
