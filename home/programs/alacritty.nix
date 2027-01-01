
{ config, lib, ... }:

let
  c = config.lib.stylix.colors.withHashtag;
in
{
  programs.alacritty = {
    enable = true;

    settings = {
      # The exact 16 swatches, instead of Stylix's base16 mapping
      colors = lib.mkForce {
        primary = {
          background = c.base00;
          foreground = c.base05;
        };
        cursor = {
          text = c.base00;
          cursor = c.base0D;
        };
        selection = {
          text = c.base07;
          background = c.base02;
        };
        normal = {
        black = "#213443";
        red = "#cf406e";
        green = "#4db465";
        yellow = "#b58cb6";
        blue = "#44659b";
        magenta = "#839cd4";
        cyan = "#4d749d";
        white = "#a6b3c4";
        };
        bright = {
        black = "#60789a";
        red = "#dca3c4";
        green = "#9eeeaf";
        yellow = "#c49fca";
        blue = "#9eb7ef";
        magenta = "#c59eca";
        cyan = "#91c0da";
        white = "#e5e4cf";
        };
      };

      font = {
        normal.family = lib.mkForce "JetBrainsMono Nerd Font";
        size = lib.mkForce 13;
      };

      window = {
        padding = {
          x = 8;
          y = 8;
        };
        decorations = "none";
      };

      scrolling.history = 10000;

      cursor = {
        style = {
          shape = "Block";
          blinking = "Off";
        };
      };

      selection.save_to_clipboard = true;

      # Login shell, so that zsh reads .zprofile
      terminal.shell = {
        program = "zsh";
        args = [ "-l" ];
      };
    };
  };
}
