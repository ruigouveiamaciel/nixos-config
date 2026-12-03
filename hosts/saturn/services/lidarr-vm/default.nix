{
  pkgs,
  config,
  lib,
  ...
}: let
  vmName = "media-management-vm";
  journalId = lib.replaceStrings ["-"] [""] config.microvm.vms."${vmName}".config.config.microvm.machineId;
  hostUid = config.users.users.microvm.uid;
  hostGid = config.users.groups."${config.users.users.microvm.group}".gid;
in {
  microvm.vms."${vmName}" = {
    inherit pkgs;

    config = ./vm-base.nix;

    specialArgs = {
      inherit hostUid hostGid vmName;
    };
  };

  boot.postBootCommands = ''
    mkdir -p /persist/services/${vmName}/{containers,lidarr,sonarr,radarr}
    chown ${toString hostUid}:${toString hostGid} -R /persist/services/${vmName}
    chmod 750 -R /persist/services/${vmName}
  '';

  systemd.tmpfiles.rules = [
    "L+ /var/log/journal/${journalId} - - - - /persist/var/lib/microvms/${vmName}/journal/${journalId}"
  ];
}
