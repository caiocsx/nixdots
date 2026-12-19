{
  lib,
  osConfig,
  pkgs,
  theme,
  ...
}:
let
  weatherScript = import ./scripts/quickshell/weather.nix { inherit pkgs; };
  bluetoothScripts = import ./scripts/quickshell/bluetooth.nix { inherit lib pkgs; };
  inherit (bluetoothScripts) bluetoothPowerScript bluetoothDeviceScript;

  quickshellConfig = pkgs.runCommand "quickshell-config" { } ''
    mkdir -p "$out/config"
    cp -R ${./quickshell}/. "$out/"
    cat > "$out/config/StylixTokens.js" <<'EOF'
    .pragma library

    var background = "${theme.colors.background}"
    var surface = "${theme.colors.surface}"
    var foreground = "${theme.colors.foreground}"
    var muted = "${theme.colors.muted}"
    var accent = "${theme.colors.accent}"
    var red = "${theme.colors.red}"
    var orange = "${theme.colors.orange}"
    var yellow = "${theme.colors.yellow}"
    var green = "${theme.colors.green}"
    var cyan = "${theme.colors.cyan}"
    var blue = "${theme.colors.blue}"
    var magenta = "${theme.colors.magenta}"
    var purple = "${theme.colors.purple}"
    var fontFamily = "${theme.fonts.monospace.regular}"
    var iconFont = "${theme.fonts.monospace.proportional}"
    var shellOpacity = ${toString theme.opacity.shell}
    var radius = ${toString theme.borders.radius}
    var borderWidth = ${toString theme.borders.width}
    var brightnessAvailable = ${lib.boolToString (osConfig.networking.hostName == "hyperion")}
    var batteryAvailable = ${lib.boolToString (osConfig.networking.hostName == "hyperion")}
    var weatherScript = "${lib.getExe weatherScript}"
    var bluetoothPowerScript = "${lib.getExe bluetoothPowerScript}"
    var bluetoothDeviceScript = "${lib.getExe bluetoothDeviceScript}"
    EOF
  '';
in
{
  programs.quickshell = {
    enable = true;
    systemd.enable = true;
    activeConfig = "default";
    configs.default = quickshellConfig;
  };
}
