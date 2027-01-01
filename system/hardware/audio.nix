{
  config,
  lib,
  pkgs,
  modules,
  ...
}:

{
  imports = with modules; [
    pipewire
    wireplumber
  ];

  programs = {
    wireplumber.enable = true;

    pipewire = {
      enable = true;
      alsa.enable = true;
      jack.enable = true;

      settings."10-session-components"."context.exec" = [
        { path = lib.getExe' config.programs.wireplumber.package "wireplumber"; }
        { path = lib.getExe' config.programs.pipewire.package "pipewire-pulse"; }
      ];
    };
  };

  environment.systemPackages = with pkgs; [
    pavucontrol
    alsa-utils
  ];
}
