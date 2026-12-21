{ pkgs }:
pkgs.writeShellApplication {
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
    mkdir -p "$(dirname "$CACHE")"
    TMP=$(mktemp "$CACHE.XXXXXX")
    trap 'rm -f "$TMP"' EXIT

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

    CURRENT="temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,wind_speed_10m,is_day,uv_index,cloud_cover"
    HOURLY="temperature_2m,weather_code,is_day,precipitation_probability"
    DAILY="weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,precipitation_sum,sunrise,sunset"

    if curl -fsSL --max-time 20 --get https://api.open-meteo.com/v1/forecast \
      --data-urlencode "latitude=$LAT" --data-urlencode "longitude=$LON" \
      --data "current=$CURRENT" --data "hourly=$HOURLY" --data "daily=$DAILY" \
      --data "timezone=auto" --data "forecast_days=5" \
      | jq --arg city "$CITY" '. + {city: $city, fetched_at: (now | floor)}' > "$TMP" \
      && jq -e '.current.temperature_2m' "$TMP" >/dev/null 2>&1; then
      mv "$TMP" "$CACHE"
      exit 0
    fi

    echo "weather: failed to fetch weather data" >&2
    exit 1
  '';
}
