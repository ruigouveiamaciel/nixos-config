{
  pkgs,
  config,
  lib,
  ...
}: let
  vmName = "media-management-vm";
  journalId = lib.replaceStrings ["-"] [""] config.microvm.vms."${vmName}".config.config.microvm.machineId;
  hostUser = config.users.users.microvm.name;
  hostGroup = config.users.users.microvm.group;
  hostUid = config.users.users."${hostUser}".uid;
  hostGid = config.users.groups."${hostGroup}".gid;
  hostKeys = config.myConstants.users.smokewow.authorized-keys;
in {
  microvm.vms."${vmName}" = {
    inherit pkgs;

    config = ./vm-base.nix;

    specialArgs = {
      inherit hostUid hostGid vmName hostKeys;
    };
  };

  systemd.tmpfiles.rules = [
    "d /persist/services/${vmName} 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/bazarr 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/flood 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/lidarr 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/prowlarr 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/qbittorrent 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/radarr 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/sonarr 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/seerr 0750 ${hostUser} ${hostGroup} -"
    "d /persist/services/${vmName}/journal 0750 ${hostUser} ${hostGroup} -"
    "Z /persist/services/${vmName} 0750 ${hostUser} ${hostGroup} -"

    "L+ /var/log/journal/${journalId} - - - - /persist/services/${vmName}/journal/${journalId}"
  ];
}
