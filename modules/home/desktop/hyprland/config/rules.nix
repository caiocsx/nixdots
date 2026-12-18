{ ... }:
{
  wayland.windowManager.hyprland.settings = {
    window_rule = [
      {
        name = "browser-workspace";
        match = {
          class = "^(brave-browser|firefox|zen|zen-beta)$";
        };
        workspace = "1 silent";
      }
      {
        name = "suppress-maximize";
        match = {
          class = ".*";
        };
        suppress_event = "maximize";
      }
      {
        name = "fix-xwayland-drags";
        match = {
          class = "^$";
          title = "^$";
          xwayland = true;
          float = true;
          fullscreen = false;
          pin = false;
        };
        no_focus = true;
      }
      {
        name = "float-system-tools";
        match = {
          class = "^(xdg-desktop-portal-gtk|org.pulseaudio.pavucontrol|[Xx]archiver|org.xfce.Xarchiver)$";
        };
        float = true;
      }
      {
        name = "float-file-dialogs";
        match = {
          title = "^(Open File|Select a File|Open Folder|Save As|Library|File Upload|File Operation Progress|Confirm to replace files|Rename).*";
        };
        float = true;
        stay_focused = true;
      }
      {
        name = "float-steam-popups";
        match = {
          class = "^[Ss]team$";
          title = "^Friends List$";
        };
        float = true;
        center = true;
        size = "380 720";
      }
      {
        name = "size-browser-dialogs";
        match = {
          class = "^(brave-browser|firefox|zen|zen-beta)$";
          title = "^(Save As|Choose Files|Open File|Open Folder)$";
        };
        size = "800 600";
        stay_focused = true;
      }
      {
        name = "pip-browser";
        match = {
          class = "^(brave-browser|firefox|zen|zen-beta)$";
          title = ".*(Picture-in-Picture|Picture in Picture).*";
        };
        float = true;
        pin = true;
        size = "480 270";
        move = "74.5% 4.25%";
        animation = "slide";
      }
    ];
    layer_rule = [
      {
        name = "prevent-overlay-animation-artifacts";
        match = {
          namespace = "^(hyprpicker|selection)$";
        };
        no_anim = true;
      }
      {
        name = "blur-waybar";
        match = {
          namespace = "^(waybar)$";
        };
        blur = true;
        ignore_alpha = 0.1;
        blur_popups = true;
      }
      {
        name = "blur-quickshell-bar";
        match = {
          namespace = "^(quickshell-bar)$";
        };
        blur = true;
        ignore_alpha = 0.1;
        blur_popups = true;
      }
      {
        name = "blur-swaync";
        match = {
          namespace = "^(swaync-control-center|swaync-notification-window)$";
        };
        blur = true;
        ignore_alpha = 0.1;
        animation = "slide left";
      }
      {
        name = "blur-vicinae";
        match = {
          namespace = "vicinae";
        };
        blur = true;
        ignore_alpha = 0.1;
      }
    ];
  };
}
