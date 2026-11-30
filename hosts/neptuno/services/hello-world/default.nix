{
  inputs,
  pkgs,
  ...
}: {
  # Declarative MicroVM, built and started with the host system.
  #
  # The guest config is evaluated as a fully standalone NixOS system
  # by the microvm host module (it applies the microvm guest module
  # automatically), so ./vm.nix does not see this repo's specialArgs
  # (myModulesPath, etc.) — keep guest configs self-contained.
  microvm.vms.hello-world = {
    # Defaults to the host's pkgs, which works fine with the qemu
    # hypervisor. Only cloud-hypervisor needs the microvm overlay.
    inherit pkgs;

    config = ./vm.nix;
  };

  # QEMU's slirp port forward binds 0.0.0.0:8080 on the host; open it
  # so the page is reachable from the LAN. Not needed for localhost.
  networking.firewall.allowedTCPPorts = [8080];
}
