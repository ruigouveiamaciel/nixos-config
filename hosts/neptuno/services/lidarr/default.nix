{
  pkgs,
  ...
}: {
  # Declarative MicroVM that runs podman *inside* the guest, which in
  # turn hosts Lidarr (mirrors saturn's services/lidarr.nix).
  #
  # The guest config is evaluated as a fully standalone NixOS system
  # by the microvm host module, so ./vm.nix must stay self-contained
  # (no repo specialArgs like myModulesPath).
  microvm.vms.lidarr = {
    # Defaults to the host's pkgs, which works fine with the qemu
    # hypervisor. Only cloud-hypervisor needs the microvm overlay.
    inherit pkgs;

    config = ./vm.nix;
  };

  # QEMU's slirp port forward binds 0.0.0.0:8686 on the host; open it
  # so the web UI is reachable from the LAN. Not needed for localhost.
  networking.firewall.allowedTCPPorts = [8686];
}
