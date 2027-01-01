{ pkgs, modules, ... }:

{
  imports = [ modules.limine ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    loader.efi.canTouchEfiVariables = true;
  };

  finit.runlevel = 3;

  programs.limine = {
    enable = true;
    maxGenerations = 10;
    settings.editor_enabled = true;
  };
}
