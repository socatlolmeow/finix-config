{ pkgs, ... }:

{
  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "ums_realtek"
    "usb_storage"
    "usbhid"
    "uas"
    "sd_mod"
    "sr_mod"
  ];
  boot.kernelModules = [
    "kvm-intel"
  ];

  hardware.firmware = [ pkgs.linux-firmware ];
  hardware.cpu.intel.updateMicrocode = true;

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/68c64122-7182-452f-9e06-20d7bfb8cea5";
    fsType = "xfs";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/7546-64EE";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  fileSystems."/mnt/Games" = {
    device = "/dev/disk/by-uuid/FE78366778361F39";
    fsType = "ntfs-3g";
    noCheck = true;
    options = [
      "uid=1000"
      "gid=100"
      "umask=000"
      "nofail"
    ];
  };

  swapDevices = [ { device = "/swapfile"; } ];
}
