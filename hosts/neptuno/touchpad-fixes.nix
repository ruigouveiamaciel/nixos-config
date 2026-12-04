{
  pkgs,
  ...
}: let
  resetScript = pkgs.writeShellScript "fw12-touchpad-reset" ''
    shopt -s nullglob
    driver=/sys/bus/hid/drivers/hid-multitouch
    devs=()
    for _ in $(seq 1 30); do
      for dev in "$driver"/*:093A:0239.*; do
        devs+=("$(basename "$dev")")
      done
      [ ''${#devs[@]} -gt 0 ] && break
      sleep 1
    done
    for name in "''${devs[@]}"; do
      echo "$name" > "$driver/unbind" || true
      sleep 1
      echo "$name" > "$driver/bind" || true
    done
  '';

  mkService = {
    description = "Rebind Framework 12 touchpad to recover from stuck bottom-right cursor";
    unitConfig.ConditionPathExists = ["/sys/bus/hid/drivers/hid-multitouch"];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${resetScript}";
    };
  };
in {
  systemd.services.fw12-touchpad-reset = mkService // {
    wantedBy = ["multi-user.target"];
    after = ["systemd-udevd.service" "multi-user.target"];
  };

  systemd.services.fw12-touchpad-reset-after-resume = mkService // {
    wantedBy = ["suspend.target" "hibernate.target" "hybrid-sleep.target" "suspend-then-hibernate.target"];
    after = ["systemd-suspend.service" "systemd-hibernate.service" "systemd-hybrid-sleep.service" "systemd-suspend-then-hibernate.service"];
  };
}
