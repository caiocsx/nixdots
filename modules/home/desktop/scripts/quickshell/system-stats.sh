awk '/^cpu / {print $2,$3,$4,$5,$6,$7,$8,$9; exit}' /proc/stat
awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2} END {print t, a}' /proc/meminfo

temp=0
for sensor in /sys/class/hwmon/hwmon*; do
  case "$(cat "$sensor/name" 2>/dev/null)" in
    coretemp|k10temp|zenpower|cpu_thermal)
      temp=$(cat "$sensor/temp1_input" 2>/dev/null)
      break
      ;;
  esac
done
if [ "${temp:-0}" = 0 ]; then
  temp=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo 0)
fi
echo "$temp"

# Keep the same KiB units as /proc/meminfo.
df -k --output=used,size / | awk 'NR == 2 {print $1, $2}'
