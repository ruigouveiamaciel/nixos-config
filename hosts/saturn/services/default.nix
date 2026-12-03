{inputs, ...}: {
  imports = [
    inputs.microvm-nix.nixosModules.host

    # ./bazarr.nix
    # ./sonarr.nix
    # ./radarr.nix
    # ./lidarr.nix
    ./media-arr-vm
    # ./prowlarr.nix
    # ./flaresolverr.nix
    ./forgejo.nix
    # ./fava.nix
    ./flood.nix
    ./qbittorrent.nix
    # ./seerr.nix
    ./jellyfin.nix
    ./navidrome.nix
    ./homepage.nix
    # ./home-assistant.nix
    ./immich.nix
    ./restic.nix
    ./paperless.nix
    # ./searxng.nix
    ./ttrss.nix
    ./unifi.nix
    ./openspeedtest.nix
  ];

  users.users.microvm.uid = 990;

  security.apparmor.enable = true;
  virtualisation = {
    podman.enable = true;
    oci-containers.backend = "podman";
  };

  boot.postBootCommands = ''
    mkdir -p /persist/media/{anime,movies,tvshows,personal,music,downloads,test}
    chown nobody:nogroup -R /persist/media
    chmod 777 -R /persist/media
  '';

  fileSystems."/persist/forced/media" = {
    device = "/persist/media";
    fsType = "fuse.bindfs";
    options = [
      "force-user=nobody"
      "force-group=nogroup"
      "create-for-user=nobody"
      "create-for-group=nogroup"
      "perms=0777"
    ];
  };
}
