pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// NetworkManager state and Wi-Fi actions used by the bar and Network popup.
Singleton {
    id: root

    property bool enabled: false
    property bool hasWifi: false
    property bool busy: false
    property string wifiDevice: ""
    property string ssid: ""
    property int wifiSignal: 0

    property string ethDevice: ""
    property bool ethConnected: false
    property string ethSpeed: ""
    readonly property bool online: ethConnected || ssid !== ""

    property real rxRateBps: 0
    property real txRateBps: 0
    property real totalRxBytes: 0
    property real totalTxBytes: 0

    property var networks: []
    readonly property var knownNetworks: networks.filter(n => n.known || n.active)
    readonly property var otherNetworks: networks.filter(n => !n.known && !n.active)
    property bool scanning: false
    property string connecting: ""
    property string error: ""
    property string connectErrorSsid: ""
    property string connectError: ""
    property bool scanAfterStatus: false
    property bool scanRetryAttempted: false

    function fields(value, separator) {
        const values = [];
        let part = "", escaped = false;
        for (const ch of (value ?? "")) {
            if (escaped) {
                part += ch;
                escaped = false;
            } else if (ch === "\\")
                escaped = true;
            else if (ch === separator) {
                values.push(part);
                part = "";
            } else
                part += ch;
        }
        if (escaped)
            part += "\\";
        values.push(part);
        return values;
    }

    function refresh(withScan) {
        if (withScan) {
            scanAfterStatus = true;
            scanRetryAttempted = false;
        }
        if (!statusProc.running)
            statusProc.running = true;
    }

    function toggle() {
        if (busy)
            return;
        error = "";
        busy = true;
        toggleProc.targetEnabled = !enabled;
        scanAfterStatus = toggleProc.targetEnabled;
        scanRetryAttempted = false;
        toggleProc.errorText = "";
        toggleProc.command = ["nmcli", "radio", "wifi", toggleProc.targetEnabled ? "on" : "off"];
        toggleProc.running = true;
    }

    function scan(force, manual) {
        if (!enabled || scanning)
            return;
        error = "";
        scanning = true;
        scanProc.manual = manual === undefined ? !!force : !!manual;
        scanProc.stderrText = "";
        scanProc.command = ["sh", "-c", scanScript, "sh", force ? "yes" : "auto"];
        scanProc.running = true;
    }

    function clearConnectError(ssid) {
        if (!ssid || connectErrorSsid === ssid) {
            connectErrorSsid = "";
            connectError = "";
        }
    }

    function connect(net, password) {
        if (!net || !net.ssid || connecting !== "")
            return;
        if (net.secure && !net.known && !(password ?? "")) {
            error = "Enter the Wi-Fi password to connect.";
            return;
        }
        error = "";
        clearConnectError(net.ssid);
        connecting = net.ssid;
        connectProc.targetSsid = net.ssid;
        connectProc.wasKnown = !!net.known;
        connectProc.wasPasswordAttempt = !!(net.secure && !net.known && (password ?? ""));
        connectProc.errorText = "";
        connectProc.command = net.known ? (wifiDevice ? ["nmcli", "--wait", "30", "connection", "up", "uuid", net.uuid, "ifname", wifiDevice] : ["nmcli", "--wait", "30", "connection", "up", "uuid", net.uuid]) : net.secure ? (wifiDevice ? ["nmcli", "--wait", "30", "device", "wifi", "connect", net.ssid, "password", password, "ifname", wifiDevice] : ["nmcli", "--wait", "30", "device", "wifi", "connect", net.ssid, "password", password]) : (wifiDevice ? ["nmcli", "--wait", "30", "device", "wifi", "connect", net.ssid, "ifname", wifiDevice] : ["nmcli", "--wait", "30", "device", "wifi", "connect", net.ssid]);
        connectProc.running = true;
    }

    function disconnect() {
        if (!wifiDevice || connecting !== "")
            return;
        connecting = ssid || "Wi-Fi";
        connectProc.errorText = "";
        connectProc.command = ["nmcli", "device", "disconnect", wifiDevice];
        connectProc.running = true;
    }

    function forget(net) {
        if (!net || !net.uuid || busy)
            return;
        error = "";
        busy = true;
        forgetProc.errorText = "";
        forgetProc.command = ["nmcli", "connection", "delete", "uuid", net.uuid];
        forgetProc.running = true;
    }

    function formatRate(bps) {
        if (bps < 1024)
            return Math.round(bps) + " B/s";
        if (bps < 1024 * 1024)
            return (bps / 1024).toFixed(1) + " KB/s";
        return (bps / (1024 * 1024)).toFixed(1) + " MB/s";
    }
    function formatBytes(bytes) {
        if (bytes < 1024)
            return Math.round(bytes) + " B";
        if (bytes < 1024 * 1024)
            return (bytes / 1024).toFixed(1) + " KB";
        if (bytes < 1024 * 1024 * 1024)
            return (bytes / (1024 * 1024)).toFixed(1) + " MB";
        return (bytes / (1024 * 1024 * 1024)).toFixed(2) + " GB";
    }

    function refreshDetails() {
        if (!detailsProc.running)
            detailsProc.running = true;
    }
    readonly property string statusScript: ['radio=$(nmcli -t radio wifi 2>/dev/null)', 'dev=$(nmcli -t -f DEVICE,TYPE,STATE device 2>/dev/null)', 'w=$(printf "%s\\n" "$dev" | awk -F: \'$2=="wifi" && $3 ~ /^connected/ {print $1; exit}\')', 'e=$(printf "%s\\n" "$dev" | awk -F: \'$2=="ethernet" && $3 ~ /^connected/ {print $1; exit}\')', '[ -z "$e" ] && e=$(printf "%s\\n" "$dev" | awk -F: \'$2=="ethernet" {print $1; exit}\')', 'printf "RADIO|%s\\n" "$radio"', 'printf "HAS_WIFI|%s\\n" "$(printf "%s\\n" "$dev" | awk -F: \'$2=="wifi" {print "1"; exit}\')"', 'printf "WIFI_DEV|%s\\n" "$w"', 'if [ -n "$w" ]; then', '  printf "WIFI_SSID|%s\\n" "$(nmcli -g GENERAL.CONNECTION device show "$w" 2>/dev/null | head -n1)"', '  printf "WIFI_SIG|%s\\n" "$(nmcli -t --escape no -f IN-USE,SIGNAL device wifi list --rescan no 2>/dev/null | awk -F: \'$1=="*" {print $2; exit}\')"', '  printf "WIFI_IP|%s\\n" "$(ip -4 -o addr show dev "$w" 2>/dev/null | awk \'{print $4; exit}\')"', 'fi', 'printf "ETH_DEV|%s\\n" "$e"', 'if [ -n "$e" ]; then', '  eth_state=$(printf "%s\\n" "$dev" | awk -F: -v d="$e" \'$1==d {print $3; exit}\')', '  printf "ETH_STATE|%s\\n" "$eth_state"', '  printf "ETH_IP|%s\\n" "$(ip -4 -o addr show dev "$e" 2>/dev/null | awk \'{print $4; exit}\')"', '  printf "ETH_SPEED|%s\\n" "$(cat "/sys/class/net/$e/speed" 2>/dev/null)"', 'fi', 'gw=$(ip route show default 2>/dev/null | awk \'/default/ {print $3; exit}\')', 'printf "GW|%s\\n" "$gw"'].join("\n")

    Process {
        id: statusProc
        command: ["sh", "-c", root.statusScript]
        stdout: StdioCollector {
            onStreamFinished: {
                const map = {};
                for (const line of text.split("\n")) {
                    const sep = line.indexOf("|");
                    if (sep > 0)
                        map[line.slice(0, sep)] = line.slice(sep + 1);
                }
                root.enabled = map.RADIO === "enabled";
                root.hasWifi = map.HAS_WIFI === "1";
                root.wifiDevice = map.WIFI_DEV ?? "";
                root.ssid = root.enabled ? (map.WIFI_SSID ?? "") : "";
                root.wifiSignal = root.ssid !== "" ? Math.max(0, Math.min(100, parseInt(map.WIFI_SIG) || 0)) : 0;
                root.ethDevice = map.ETH_DEV ?? "";
                root.ethConnected = /^connected/.test(map.ETH_STATE ?? "");
                const speed = parseInt(map.ETH_SPEED);
                root.ethSpeed = speed > 0 ? (speed >= 1000 ? speed / 1000 + " Gb/s" : speed + " Mb/s") : "";
                if (root.scanAfterStatus && !root.busy) {
                    if (root.enabled) {
                        root.scanAfterStatus = false;
                        root.scan(true, false);
                    } else {
                        root.scanAfterStatus = false;
                        if (!root.scanRetryAttempted) {
                            // Radio can report disabled briefly after toggle-on; retry once.
                            root.scanRetryAttempted = true;
                            scanRetryTimer.restart();
                        }
                    }
                }
            }
        }
    }

    Process {
        id: toggleProc
        property bool targetEnabled: false
        property string errorText: ""
        stderr: StdioCollector {
            onStreamFinished: toggleProc.errorText = text.trim()
        }
        onExited: (code, status) => {
            root.busy = false;
            if (code !== 0)
                root.error = errorText || "Could not change Wi-Fi state.";
            root.refresh();
            if (code === 0 && targetEnabled)
                root.scanAfterStatus = true;
            if (code === 0 && !targetEnabled)
                root.networks = [];
        }
    }

    readonly property string scanScript: ['list=$(timeout 20 nmcli -t --escape yes -f IN-USE,SIGNAL,SECURITY,SSID device wifi list --rescan "$1" 2>&1)', 'rc=$?', 'if [ "$rc" -ne 0 ]; then printf "%s\\n" "$list" >&2; exit "$rc"; fi', 'printf "%s\\n" "$list" | sed "s/^/N|/"', 'nmcli -t --escape yes -f UUID,TYPE connection show 2>/dev/null | while IFS= read -r row; do', '  case "$row" in *:802-11-wireless)', '    uuid=${row%:*}', '    ssid=$(nmcli -g 802-11-wireless.ssid connection show uuid "$uuid" 2>/dev/null)', '    [ -n "$ssid" ] && printf "K|%s|%s\\n" "$ssid" "$uuid";;', '  esac', 'done'].join("\n")

    Process {
        id: scanProc
        property string stderrText: ""
        property bool manual: false
        stdout: StdioCollector {
            onStreamFinished: {
                const saved = {};
                const aps = {};
                const lines = text.split("\n");
                for (const line of lines) {
                    if (!line.startsWith("K|"))
                        continue;
                    const record = line.slice(2);
                    const sep = record.lastIndexOf("|");
                    if (sep < 0)
                        continue;
                    const name = record.slice(0, sep);
                    const uuid = record.slice(sep + 1);
                    if (name && uuid && !saved[name])
                        saved[name] = uuid;
                }
                for (const line of lines) {
                    if (!line.startsWith("N|"))
                        continue;
                    const f = root.fields(line.slice(2), ":");
                    if (f.length < 4)
                        continue;
                    const name = f.slice(3).join(":");
                    if (!name)
                        continue;
                    const sec = f[2];
                    const suppressed = root.connectErrorSsid !== "" && name === root.connectErrorSsid;
                    const item = {
                        ssid: name,
                        signal: parseInt(f[1]) || 0,
                        security: !sec || sec === "--" ? "Open network" : sec,
                        secure: !!sec && sec !== "--",
                        active: f[0].trim() === "*",
                        known: !suppressed && saved[name] !== undefined,
                        uuid: suppressed ? "" : (saved[name] ?? "")
                    };
                    if (!aps[name] || item.active || (!aps[name].active && item.signal > aps[name].signal))
                        aps[name] = item;
                }
                root.networks = Object.values(aps).sort((a, b) => Number(b.active) - Number(a.active) || Number(b.known) - Number(a.known) || b.signal - a.signal);
            }
        }
        stderr: StdioCollector {
            onStreamFinished: scanProc.stderrText = text.trim()
        }
        onExited: (code, status) => {
            root.scanning = false;
            if (code !== 0 && scanProc.manual)
                root.error = stderrText.split("\n").slice(-1)[0] || "Wi-Fi scan failed.";
        }
    }

    Process {
        id: connectProc
        property string errorText: ""
        property string targetSsid: ""
        property bool wasKnown: false
        property bool wasPasswordAttempt: false
        stderr: StdioCollector {
            onStreamFinished: connectProc.errorText = text.trim()
        }
        onExited: (code, status) => {
            const ssid = targetSsid;
            const wasPasswordAttempt = connectProc.wasPasswordAttempt;
            root.connecting = "";
            if (code !== 0) {
                const details = errorText.split("\n").filter(Boolean).slice(-1)[0] || "Could not connect to the selected network.";
                if (wasPasswordAttempt) {
                    // Wrong password / failed password attempt: show inline error and
                    // remove any saved profile NM may have created for this SSID so it
                    // doesn't appear under "Known Networks".
                    root.connectErrorSsid = ssid;
                    root.connectError = "Wrong password";
                    // Optimistically hide it from Known Networks immediately.
                    root.networks = root.networks.map(n => n.ssid === ssid ? Object.assign({}, n, {
                            known: false,
                            uuid: "",
                            active: false
                        }) : n);
                    cleanupWrongProc.ssid = ssid;
                    cleanupWrongProc.command = ["sh", "-c", "ssid=\"$1\"; " + "cleanup_once() { " + "  nmcli -t -f UUID,TYPE connection show 2>/dev/null | while IFS=: read -r uuid type; do " + "    case \"$type\" in 802-11-wireless|wifi) " + "      name=$(nmcli -g 802-11-wireless.ssid connection show uuid \"$uuid\" 2>/dev/null || true); " + "      if [ \"$name\" = \"$ssid\" ]; then " + "        nmcli -t -f UUID,DEVICE connection show --active 2>/dev/null | grep -Fxq \"$uuid\" && continue; " + "        nmcli connection delete uuid \"$uuid\" >/dev/null 2>&1 || true; " + "      fi ;; " + "    esac; " + "  done; " + "  nmcli -t -f NAME,TYPE connection show 2>/dev/null | while IFS=: read -r name type; do " + "    case \"$type\" in 802-11-wireless|wifi) " + "      if [ \"$name\" = \"$ssid\" ]; then nmcli connection delete id \"$name\" >/dev/null 2>&1 || true; fi ;; " + "    esac; " + "  done; " + "}; " + "sleep 0.5; cleanup_once; sleep 1; cleanup_once; sleep 2; cleanup_once", "sh", ssid];
                    cleanupWrongProc.running = true;
                    return;
                } else {
                    root.error = details;
                }
            } else {
                root.clearConnectError(ssid);
            }
            root.refresh();
            root.scan(false);
        }
    }

    Process {
        id: cleanupWrongProc
        property string ssid: ""
        onExited: (code, status) => {
            root.refresh();
            root.scan(false);
            cleanupRefreshTimer.restart();
        }
    }

    Timer {
        id: scanRetryTimer
        interval: 500
        repeat: false
        onTriggered: {
            root.scanAfterStatus = true;
            root.refresh();
        }
    }

    Timer {
        id: cleanupRefreshTimer
        interval: 1500
        repeat: false
        onTriggered: {
            root.refresh();
            root.scan(false);
        }
    }

    Process {
        id: forgetProc
        property string errorText: ""
        stderr: StdioCollector {
            onStreamFinished: forgetProc.errorText = text.trim()
        }
        onExited: (code, status) => {
            root.busy = false;
            if (code !== 0)
                root.error = errorText.split("\n").slice(-1)[0] || "Could not forget network.";
            root.refresh();
            root.scan(false);
        }
    }

    property double _lastRx: 0
    property double _lastTx: 0
    property double _lastSampleMs: 0

    Process {
        id: detailsProc
        command: ["sh", "-c", "dev=$(ip route show default 2>/dev/null | awk '/default/{print $5; exit}'); if [ -z \"$dev\" ]; then dev=$(nmcli -t -f DEVICE,TYPE,STATE device 2>/dev/null | awk -F: '$3~/^connected/{print $1; exit}'); fi; if [ -n \"$dev\" ] && [ -r /proc/net/dev ]; then awk -v d=\"$dev:\" '$1==d {print \"RX|\"$2; print \"TX|\"$10; exit}' /proc/net/dev; fi"]
        stdout: StdioCollector {
            onStreamFinished: {
                const map = {};
                for (const line of text.split("\n")) {
                    const sep = line.indexOf("|");
                    if (sep > 0)
                        map[line.slice(0, sep)] = line.slice(sep + 1).trim();
                }
                const rx = parseFloat(map.RX) || 0;
                const tx = parseFloat(map.TX) || 0;
                const now = Date.now();
                if (root._lastSampleMs > 0 && now > root._lastSampleMs) {
                    const dt = (now - root._lastSampleMs) / 1000;
                    root.rxRateBps = Math.max(0, (rx - root._lastRx) / dt);
                    root.txRateBps = Math.max(0, (tx - root._lastTx) / dt);
                }
                root._lastRx = rx;
                root._lastTx = tx;
                root._lastSampleMs = now;
                root.totalRxBytes = rx;
                root.totalTxBytes = tx;
            }
        }
    }

    Timer {
        interval: 3000
        repeat: true
        running: root.online
        triggeredOnStart: true
        onTriggered: root.refreshDetails()
    }

    Component.onCompleted: refresh()
}
