{ pkgs, modules, ... }:

{
  imports = with modules; [
    dhcpcd
    iwd
  ];

  networking.hostName = "finix";

  services = {
    dhcpcd.enable = true;
    iwd.enable = true;
  };

  environment.systemPackages = with pkgs; [
    iputils
    iproute2
  ];
}
