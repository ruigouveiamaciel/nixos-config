{
  pkgs,
  lib,
  options,
  ...
}: {
  config = lib.mkMerge ([
      {
        home.packages = with pkgs; [
          # vesktop
          signal-desktop
          slack
          zoom-us
        ];
      }
    ]
    ++ (lib.optional (options.home ? "persistence") {
      home.persistence = {
        "/persist" = {
          directories = [
            {
              directory = ".config/Signal";
              mode = "0700";
            }
            {
              directory = ".config/vesktop";
              mode = "0700";
            }
            {
              directory = ".config/Slack";
              mode = "0700";
            }
            {
              directory = ".config/zoom.us";
              mode = "0700";
            }
            {
              directory = ".zoom";
              mode = "0700";
            }
          ];
        };
      };
    }));
}
