{ modules, ... }:

{
  imports = with modules; [
    nix-daemon
    sudo
  ];

  programs.sudo.enable = true;

  services.nix-daemon = {
    enable = true;

    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      trusted-users = [
        "root"
        "@wheel"
      ];
    };
  };
}
