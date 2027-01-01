{ config, lib, pkgs, ... }:

{
  options.boot.supportedFilesystems."ntfs-3g" = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Whether to enable support for the ntfs-3g FUSE filesystem.
      '';
    };

    packages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = ''
        Packages providing ntfs-3g userspace tools and mount helpers.
      '';
    };
  };

  config = {
    environment.systemPackages = with pkgs; [
      udisks
      udiskie
      gvfs
    ];

    boot = lib.mkIf config.boot.supportedFilesystems."ntfs-3g".enable {
      supportedFilesystems."ntfs-3g".packages = [ pkgs.ntfs3g ];
      supportedFilesystems.fuse.enable = true;
    };
  };
}
