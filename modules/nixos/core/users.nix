{ pkgs, user, ... }:
{
  users = {
    defaultUserShell = pkgs.zsh;
    users.${user.name} = {
      isNormalUser = true;
      home = user.home;
      extraGroups = [
        "wheel"
      ];
    };
  };
}
