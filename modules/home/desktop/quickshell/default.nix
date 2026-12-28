{
  config,
  pkgs,
  theme,
  ...
}:

let
  quickshellRoot = "${config.home.homeDirectory}/nixdots/modules/home/desktop/quickshell";

  agentPython = pkgs.python3.withPackages (ps: [ ps.dbus-next ]);
  bluetoothAgent = pkgs.writeShellScript "quickshell-bluetooth-agent" ''
    exec ${agentPython}/bin/python3 -I ${pkgs.lib.escapeShellArg "${quickshellRoot}/scripts/bluetooth-agent.py"}
  '';

  quickshellFiles =
    builtins.filter (name: name != "core") (builtins.attrNames (builtins.readDir ./config))
    ++ [
      "core/Theme.qml"
      "core/Icons.qml"
    ];

  quickshellConfig = pkgs.runCommand "quickshell-config" { } ''
        mkdir -p "$out/core"
        ln -s ${bluetoothAgent} "$out/bluetooth-agent"

        ${builtins.concatStringsSep "\n" (
          map (file: ''
            ln -s "${quickshellRoot}/config/${file}" "$out/${file}"
          '') quickshellFiles
        )}

        cat > "$out/core/theme.js" <<'EOF'
    .pragma library

    var background = "${theme.colors.background}"
    var surface = "${theme.colors.surface}"
    var foreground = "${theme.colors.foreground}"
    var muted = "${theme.colors.muted}"
    var accent = "${theme.colors.accent}"
    var red = "${theme.colors.red}"
    var yellow = "${theme.colors.yellow}"
    var green = "${theme.colors.green}"
    var fontFamily = "${theme.fonts.monospace}"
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
