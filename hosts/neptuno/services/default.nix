{
  inputs,
  ...
}: {
  imports = [
    # Shared microvm-nix host infrastructure: `microvm.vms.*` options,
    # the `microvm@.service` systemd template and the `microvm` CLI.
    # Each MicroVM is declared in its own subdirectory, just like the
    # per-service files under hosts/saturn/services/.
    inputs.microvm-nix.nixosModules.host

    ./hello-world
    ./homepage
    ./lidarr
  ];
}
