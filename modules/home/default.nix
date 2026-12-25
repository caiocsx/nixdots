{ user, ... }:
{
  imports = [
    ./desktop
    ./theme
    ./xdg
    ./programs
    ./session.nix
  ];

  home = {
    username = user.name;
    homeDirectory = user.home;
    stateVersion = "26.05";
  };

  programs.home-manager.enable = true;
}
