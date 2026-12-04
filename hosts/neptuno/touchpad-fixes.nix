{
  config,
  pkgs,
  ...
}: let
  resetScript = pkgs.writeShellScript "fw12-touchpad-reset" ''
    shopt -s nullglob
    for dev in /sys/bus/hid/drivers/hid-multitouch/*:093A:0239.*; do
      name=$(basename "$dev")
      echo "$name" > /sys/bus/hid/drivers/hid-multitouch/unbind || true
      echo "$name" > /sys/bus/hid/drivers/hid-multitouch/bind || true
    done
  '';

  serviceConfig = {
    unitConfig.ConditionPathExists = ["/sys/bus/hid/drivers/hid-multitouch"];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${resetScript}";
    };
  };
in {
  systemd.services.fw12-touchpad-reset =
    {
      description = "Rebind Framework 12 touchpad to recover from stuck bottom-right cursor";
    }
    // serviceConfig;

  systemd.services.fw12-touchpad-reset-after-resume =
    {
      description = "Rebind Framework 12 touchpad after waking from sleep";
      wantedBy = ["suspend.target" "hibernate.target" "hybrid-sleep.target" "suspend-then-hibernate.target"];
      after = ["systemd-suspend.service" "systemd-hibernate.service" "systemd-hybrid-sleep.service" "systemd-suspend-then-hibernate.service"];
    }
    // serviceConfig;
}
