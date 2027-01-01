{ pkgs, ... }:

let
  vars = import ../../vars.nix;
in
{
  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "rebuild";
      runtimeInputs = with pkgs; [
        git
        nix
        nixos-rebuild-ng
      ];
      text = ''
        flake=${vars.flakeDir}
        host=${vars.host}
        user=${vars.username}
      '' + builtins.readFile ./rebuild.sh;
    })
  ];
}
