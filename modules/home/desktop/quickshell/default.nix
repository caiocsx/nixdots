{
  config,
  pkgs,
  theme,
  ...
}:

let
  quickshellSource = "${config.home.homeDirectory}/nixdots/modules/home/desktop/quickshell/config";
  componentFiles = map (name: "components/${name}") (
    builtins.attrNames (builtins.readDir ./config/components)
  );

  quickshellFiles =
    builtins.filter (name: name != "core" && name != "components") (
      builtins.attrNames (builtins.readDir ./config)
    )
    ++ componentFiles
    ++ [
      "core/Theme.qml"
      "core/Icons.qml"
    ];

  quickshellConfig = pkgs.runCommand "quickshell-config" { } ''
        mkdir -p "$out/core" "$out/components"

        ${builtins.concatStringsSep "\n" (
          map (file: ''
            ln -s "${quickshellSource}/${file}" "$out/${file}"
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
    var fontFamily = "${theme.fonts.monospace.regular}"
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

  home.packages = [
    pkgs.qt6.qtdeclarative
  ];
}
