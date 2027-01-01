{ modules, ... }:
{
  imports = [ modules.bluetooth ];

  services.bluetooth = {
    enable = true;
    settings.General.Experimental = true;
  };
}
