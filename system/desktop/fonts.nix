{ pkgs, ... }:

{
  fonts = {
    enableDefaultPackages = true;

    fontconfig = {
      enable = true;

      defaultFonts = {
        monospace = [ "JetBrainsMono Nerd Font Mono" ];
        sansSerif = [ "Adwaita Sans" ];
        serif = [ "Adwaita Sans" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };

    packages = with pkgs; [
      adwaita-fonts
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only
      noto-fonts
      noto-fonts-color-emoji
    ];
  };
}
