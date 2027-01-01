{ lib, pkgs, ... }:

let
  monoFont = {
    package = pkgs.nerd-fonts.jetbrains-mono;
    name = "JetBrainsMono Nerd Font Mono";
  };

  uiFont = {
    package = pkgs.adwaita-fonts;
    name = "Adwaita Sans";
  };

  fontSize = 12;
  terminalFontSize = 16;
in
{
  home.packages = with pkgs; [
    monoFont.package
    uiFont.package
    nerd-fonts.symbols-only
    noto-fonts-color-emoji
  ];

  stylix = {
    enable = true;
    enableReleaseChecks = false;
    polarity = "dark";

    base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";

    cursor = {
      name = "macOS";
      package = pkgs.apple-cursor;
      size = 16;
    };

    icons = {
      enable = true;
      package = pkgs.papirus-icon-theme;
      dark = "Papirus-Dark";
      light = "Papirus-Light";
    };

    fonts = {
      monospace = monoFont;
      sansSerif = uiFont;
      serif = uiFont;

      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };

      sizes = {
        applications = fontSize;
        desktop = fontSize;
        popups = fontSize;
        terminal = terminalFontSize;
      };
    };

    opacity.terminal = 0.89;

    targets = {
      # Stylix would otherwise make the UI font the fallback font for websites too
      fontconfig.enable = false;
      gtk.enable = true;
      qt.enable = true;
    };
  };

  gtk.enable = true;
  home.pointerCursor.gtk.enable = true;

  dconf.settings."org/gnome/desktop/interface".color-scheme =
    lib.mkDefault "prefer-dark";
}
