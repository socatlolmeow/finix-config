{ modules, pkgs, ... }:

{
  imports = with modules; [
    bash
  ];

  programs.bash.enable = true;

  # finix has no zsh module, so register the shell by hand
  environment = {
    systemPackages = [ pkgs.zsh ];
    pathsToLink = [ "/share/zsh" ];
    shells = [
      "/run/current-system/sw/bin/zsh"
      "${pkgs.zsh}/bin/zsh"
    ];

    etc = {
      # Without this file, nixpkgs' zsh looks for NixOS' /etc/set-environment
      zshenv.text = ''
        fpath+=(/run/current-system/sw/share/zsh/site-functions)
      '';
      zprofile.text = ''
        emulate sh -c '. /etc/profile'
      '';
    };
  };
}
