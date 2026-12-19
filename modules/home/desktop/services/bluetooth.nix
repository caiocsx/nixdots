{ pkgs, ... }:
{
  # Pairing agent for GUI/Quickshell-initiated BlueZ pairing.
  home.packages = [ pkgs.bluez-tools ];

  systemd.user.services.bt-agent = {
    Unit = {
      Description = "Bluetooth pairing agent";
      After = [ "bluetooth.target" ];
    };
    Service = {
      ExecStart = "${pkgs.bluez-tools}/bin/bt-agent -c NoInputNoOutput";
      Restart = "on-failure";
      RestartSec = 1;
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };
}
