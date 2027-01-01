{ pkgs, modules, ... }:

{
  imports = with modules; [
    openssh
    sysklogd
    chronyd
    polkit
    flatpak
    getty
  ];

  time.timeZone = "Europe/Berlin";

  programs.coreutils.package = pkgs.coreutils;

  services = {
    dbus.enable = true;
    udev.enable = true;
    polkit.enable = true;
    flatpak.enable = true;
    sysklogd.enable = true;
    getty.enable = true;
    chrony.enable = true;
  };

  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    shadow
    nixos-rebuild-ng

    # GNU tools for what busybox used to provide besides coreutils
    bzip2
    diffutils
    gnused
    gnutar
    gzip
    kmod
    psmisc # killall
    unzip
    xz
  ];
}
