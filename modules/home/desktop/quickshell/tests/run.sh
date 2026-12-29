#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

run_polkit() (
    theme="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/default/core/theme.js"
    if [[ ! -r "$theme" ]]; then
        echo "Missing Home Manager theme at $theme" >&2
        exit 1
    fi

    tmp=$(mktemp -d)
    trap 'rm -rf -- "$tmp"' EXIT
    cp -R config/. "$tmp/"
    cp "$theme" "$tmp/core/theme.js"
    cp tests/polkit.qml "$tmp/shell.qml"

    # A failed QML assertion can leave the event loop running.
    if ! timeout 15s dbus-run-session -- bash -c '
        export DBUS_SYSTEM_BUS_ADDRESS="$DBUS_SESSION_BUS_ADDRESS"
        exec qs -p "$1"
    ' bash "$tmp" >"$tmp/test.log" 2>&1 ||
        ! grep -Fq "Polkit form tests passed" "$tmp/test.log"; then
        cat "$tmp/test.log" >&2
        exit 1
    fi
    echo "Polkit form tests: OK"
)

run_bluetooth() {
    local python=python3 env_path output
    if ! python3 -c 'import dbus_next' 2>/dev/null; then
        env_path=$(nix build --no-link --print-out-paths --impure --expr '
            let
              repo = builtins.getFlake (toString ../../../..);
              pkgs = repo.inputs.nixpkgs.legacyPackages.${builtins.currentSystem};
            in pkgs.python3.withPackages (ps: [ ps.dbus-next ])
        ')
        python="$env_path/bin/python3"
    fi
    if ! output=$(dbus-run-session -- "$python" tests/bluetooth-agent.py 2>&1); then
        printf '%s\n' "$output" >&2
        return 1
    fi
    echo "Bluetooth agent tests: OK"
}

case "$#:${1:-}" in
    0:) run_polkit; run_bluetooth ;;
    1:polkit) run_polkit ;;
    1:bluetooth) run_bluetooth ;;
    *) echo "Usage: $0 [polkit|bluetooth]" >&2; exit 2 ;;
esac
