{ config }:
let
  palette = config.lib.stylix.colors.withHashtag;
  monospace = config.stylix.fonts.monospace.name;
in
{
  colors = {
    background = palette.base00;
    surface = palette.base01;
    foreground = palette.base05;
    muted = palette.base04;
    accent = palette.base0D;
    green = palette.base0B;
    magenta = palette.base0F;
    orange = palette.base09;
    purple = palette.base0E;
    red = palette.base08;
    yellow = palette.base0A;
  };

  fonts.monospace = monospace;
}
