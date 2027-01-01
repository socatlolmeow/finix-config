let
  vars = import ../vars.nix;
in
{
  imports = [
    ./files.nix
    ./theme
    ./programs
    ./mango.nix
    ./waybar.nix
    ./rofi.nix
    ./portals.nix
  ];

  home = {
    username = vars.username;
    homeDirectory = "/home/${vars.username}";
    stateVersion = "26.05";
  };

  programs.home-manager.enable = true;
}
