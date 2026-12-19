{ lib, pkgs }:
let
  bluetoothPowerScript = pkgs.writeShellApplication {
    name = "quickshell-bluetooth-power";
    runtimeInputs = with pkgs; [
      bluez
      coreutils
      gawk
      util-linux
    ];
    text = ''
      action="''${1:-}"
      wait_seconds="''${QS_BT_POWER_WAIT_SECONDS:-2}"

      controllers() {
        timeout 2s bluetoothctl list 2>/dev/null | awk '{print $2}'
      }

      powered() {
        local controller
        for controller in $(controllers); do
          if timeout 2s bluetoothctl show "$controller" 2>/dev/null | grep -q "Powered: yes"; then
            return 0
          fi
        done
        return 1
      }

      wait_powered() {
        local deadline=$((SECONDS + wait_seconds))
        while :; do
          powered && return 0
          (( SECONDS < deadline )) || return 1
          sleep 0.2
        done
      }

      wait_unpowered() {
        local deadline=$((SECONDS + wait_seconds))
        while :; do
          powered || return 0
          (( SECONDS < deadline )) || return 1
          sleep 0.2
        done
      }

      power_on() {
        rfkill unblock bluetooth || true
        wait_powered && return 0
        timeout 5s bluetoothctl power on >/dev/null 2>&1 || true
        wait_powered
      }

      power_off() {
        local ids=()
        local id device
        while read -r id device _; do
          if [[ "$id" =~ ^[0-9]+$ && "$device" == hci* ]]; then
            ids+=("$id")
          fi
        done < <(LC_ALL=C rfkill --raw --noheadings --output ID,DEVICE list bluetooth 2>/dev/null || true)

        if (( ''${#ids[@]} > 0 )); then
          rfkill block "''${ids[@]}" || true
        else
          rfkill block bluetooth || true
        fi

        timeout 5s bluetoothctl power off >/dev/null 2>&1 || true
        wait_unpowered
      }

      case "$action" in
        on) power_on ;;
        off) power_off ;;
        toggle)
          if powered; then power_off; else power_on; fi
          ;;
        is-on) powered ;;
        *)
          echo "Usage: quickshell-bluetooth-power <on|off|toggle|is-on>" >&2
          exit 2
          ;;
      esac
    '';
  };

  bluetoothDeviceScript = pkgs.writeShellApplication {
    name = "quickshell-bluetooth-device";
    runtimeInputs = with pkgs; [
      bluez
      coreutils
      gnugrep
    ];
    text = ''
      action="''${1:-}"
      address="''${2:-}"

      usage() {
        echo "Usage: quickshell-bluetooth-device <pair|connect|disconnect|forget> <address>" >&2
        exit 2
      }

      [[ "$action" == "pair" || "$action" == "connect" || "$action" == "disconnect" || "$action" == "forget" ]] || usage
      [[ "$address" =~ ^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$ ]] || usage

      powered() {
        timeout 2s bluetoothctl show 2>/dev/null | grep -q "Powered: yes"
      }

      ensure_powered() {
        powered && return 0
        ${lib.getExe bluetoothPowerScript} on || true
      }

      trust_device() {
        timeout 5s bluetoothctl trust "$address" >/dev/null 2>&1 || true
      }

      case "$action" in
        pair)
          ensure_powered
          timeout 30s bluetoothctl pair "$address" >/dev/null 2>&1 || true
          ;;
        connect)
          ensure_powered
          trust_device
          timeout 20s bluetoothctl connect "$address" >/dev/null 2>&1 || true
          ;;
        disconnect)
          timeout 10s bluetoothctl disconnect "$address" >/dev/null 2>&1 || true
          ;;
        forget)
          ensure_powered
          timeout 10s bluetoothctl disconnect "$address" >/dev/null 2>&1 || true
          timeout 10s bluetoothctl remove "$address" >/dev/null 2>&1 || true
          ;;
      esac
    '';
  };
in
{
  inherit bluetoothPowerScript bluetoothDeviceScript;
}
