{ pkgs, ... }:

{
  imports = [ ./librewolf.nix ];

  programs.mango.enable = true;

  environment.systemPackages = with pkgs; [
    # desktop session (used by home/mango.nix)
    awww # wallpaper
    cliphist
    grim
    jq
    playerctl
    rofi
    slurp
    wl-clipboard
    xwayland

    # applications
    cava
    lutris
    mpv
    mullvad-vpn
    signal-desktop
    thunar

    # gaming
    protonup-qt
    (steam.override {
      extraProfile = ''
        export STEAM_EXTRA_COMPAT_TOOLS_PATHS=${proton-ge-bin.steamcompattool}
      '';
    })
    steam-run

    # tools
    clang-tools
    gcc
    openssh
    yt-dlp # for drift
  ];
}
