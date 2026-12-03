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
  hostUser = config.users.users.microvm.name;
  hostGroup = config.users.users.microvm.group;
in {
  microvm.vms."${vmName}" = {
    inherit pkgs;

    config = ./vm-base.nix;

    specialArgs = {
      inherit hostUid hostGid vmName;
    };
  };

  # Persistent state dirs for the VM. tmpfiles handles creation and
  # ownership on every boot (and activation), running before the
  # microvm@ services start. Guest files land here already owned by
  # microvm (virtiofsd + uid translation run as that user), so
  # non-recursive 'd' rules are enough — no chown -R needed.
  systemd.tmpfiles.rules = [
    "d /persist/services/${vmName} 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/containers 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/lidarr 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/sonarr 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/radarr 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/journal 0750 ${hostUser} ${hostGroup} -"

    "L+ /var/log/journal/${journalId} - - - - /persist/services/${vmName}/journal/${journalId}"
  ];
}
