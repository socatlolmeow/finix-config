{ config, pkgs, ... }:

let
  vars = import ../../vars.nix;
in
{
  users.users.${vars.username} = {
    isNormalUser = true;
    shell = pkgs.zsh;

    extraGroups = [
      "wheel"
      "video"
      "input"
      "audio"
      "render"
      config.services.seatd.group
    ];
  };
}
