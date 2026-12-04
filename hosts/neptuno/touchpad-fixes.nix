{
  pkgs,
  ...
}: let
  recoverText = ''
    set -u

    hid_driver=/sys/bus/hid/drivers/hid-multitouch

    touchpad_ok() {
      grep -q "093A:0239 Touchpad" /proc/bus/input/devices
    }

    wait_for_device() {
      local i dev
      for i in $(seq 1 30); do
        for dev in "$hid_driver"/*:093A:0239.*; do
          [ -e "$dev" ] && return 0
        done
        sleep 1
      done
      return 1
    }

    hid_rebind() {
      local found=1 dev name
      for dev in "$hid_driver"/*:093A:0239.*; do
        [ -e "$dev" ] || continue
        found=0
        name="''${dev##*/}"
        echo "$name" > "$hid_driver/unbind" 2>/dev/null || true
        sleep 2
        echo "$name" > "$hid_driver/bind" 2>/dev/null || true
      done
      return "$found"
    }

    i2c_rebind() {
      local dev name driver
      for dev in /sys/bus/i2c/devices/i2c-PIXA3854:*; do
        [ -e "$dev" ] || continue
        [ -e "$dev/driver" ] || continue
        name="''${dev##*/}"
        driver="$(readlink -f "$dev/driver")"
        echo "$name" > "$driver/unbind" 2>/dev/null || true
        sleep 2
        echo "$name" > "$driver/bind" 2>/dev/null || true
      done
    }

    pci_rebind() {
      local dev client adapter pci driver name i
      for dev in /sys/bus/i2c/devices/i2c-PIXA3854:*; do
        [ -e "$dev" ] || continue
        client="$(readlink -f "$dev")"
        adapter="$(dirname "$client")"
        pci="$(dirname "$adapter")"
        case "$pci" in
          /sys/devices/pci*) ;;
          *) continue ;;
        esac
        [ -e "$pci/driver" ] || continue
        driver="$(readlink -f "$pci/driver")"
        name="$(basename "$pci")"
        echo "$name" > "$driver/unbind" 2>/dev/null || true
        sleep 2
        echo "$name" > "$driver/bind" 2>/dev/null || true
        for i in $(seq 1 10); do
          [ -e "$dev" ] && break
          sleep 1
        done
        [ -e "$dev" ] && echo "''${dev##*/}" > /sys/bus/i2c/drivers_probe 2>/dev/null || true
      done
    }

    recover_pass() {
      hid_rebind && sleep 3 || true
      touchpad_ok && return 0
      i2c_rebind
      sleep 3
      touchpad_ok && return 0
      pci_rebind
      sleep 5
      touchpad_ok
    }

    wait_for_device || exit 1
    sleep 2

    if [ "''${1:-}" = "force" ]; then
      hid_rebind || true
      sleep 3
    fi

    attempt=1
    while :; do
      if touchpad_ok; then
        sleep 8
        if touchpad_ok; then
          echo "fw12-touchpad-recover: touchpad ok"
          exit 0
        fi
        echo "fw12-touchpad-recover: touchpad lost after settling"
      fi
      if [ "$attempt" -gt 3 ]; then
        echo "fw12-touchpad-recover: recovery failed" >&2
        exit 1
      fi
      echo "fw12-touchpad-recover: recovering (attempt $attempt)"
      recover_pass
      attempt=$((attempt + 1))
      sleep 5
    done
  '';

  recover = pkgs.writeShellScriptBin "fw12-touchpad-recover" recoverText;

  mkService = {
    description = "Recover Framework 12 touchpad from failed precision mode switch";
    unitConfig.ConditionPathExists = ["/sys/bus/hid/drivers/hid-multitouch"];
    serviceConfig = {
      Type = "oneshot";
    };
  };
in {
  environment.systemPackages = [recover];

  systemd.services.fw12-touchpad-reset = mkService // {
    wantedBy = ["multi-user.target"];
    after = ["systemd-udevd.service" "multi-user.target"];
    serviceConfig.ExecStart = "${recover}/bin/fw12-touchpad-recover force";
  };

  systemd.services.fw12-touchpad-reset-after-resume = mkService // {
    wantedBy = ["suspend.target" "hibernate.target" "hybrid-sleep.target" "suspend-then-hibernate.target"];
    after = ["systemd-suspend.service" "systemd-hibernate.service" "systemd-hybrid-sleep.service" "systemd-suspend-then-hibernate.service"];
    serviceConfig.ExecStart = "${recover}/bin/fw12-touchpad-recover";
  };
}
