{
  lib,
  osConfig,
  pkgs,
  theme,
  ...
}:
let
  weatherScript = pkgs.writeShellApplication {
    name = "quickshell-weather";
    runtimeInputs = with pkgs; [
      coreutils
      curl
      jq
    ];
    text = ''
      LAT="''${1:-}"
      LON="''${2:-}"
      CITY="''${3:-}"
      CACHE="''${4:-$HOME/.cache/quickshell/weather.json}"
      TMP="$CACHE.tmp"
      mkdir -p "$(dirname "$CACHE")"

      if [ -z "$LAT" ] || [ -z "$LON" ]; then
        loc=$(curl -fsSL --max-time 10 https://ipinfo.io/json) || {
          echo "weather: failed to detect location" >&2
          exit 1
        }
        LAT=$(printf '%s' "$loc" | jq -r '.loc' | cut -d, -f1)
        LON=$(printf '%s' "$loc" | jq -r '.loc' | cut -d, -f2)
        if [ -z "$CITY" ]; then
          CITY=$(printf '%s' "$loc" | jq -r '.city // ""')
        fi
      fi

      URL="https://api.open-meteo.com/v1/forecast?latitude=$LAT&longitude=$LON&current=temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,wind_speed_10m,is_day&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max&timezone=auto&forecast_days=5"

      if curl -fsSL --max-time 20 "$URL" | jq --arg city "$CITY" '. + { city: $city }' > "$TMP" 2>/dev/null \
        && jq -e '.current.temperature_2m' "$TMP" >/dev/null 2>&1; then
        mv "$TMP" "$CACHE"
        exit 0
      fi

      rm -f "$TMP"
      echo "weather: failed to fetch weather data" >&2
      exit 1
    '';
  };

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
    EOF
  '';
in
{
  programs.quickshell = {
    enable = true;
    activeConfig = "default";
    configs.default = quickshellConfig;

    # Keep the current Waybar session as the default while the new shell is
    # tested. Start this config manually with `qs -c default` for now.
    systemd.enable = false;
  };
}
