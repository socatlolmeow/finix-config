{ lib, pkgs, ... }:

let
  # Fonts for web content only. The browser UI font is in userChrome.css.
  # Set explicitly so old values saved in the profile get overwritten.
  browserFonts = {
    serif = "JetBrainsMono Nerd Font";
    sans-serif = "JetBrainsMono Nerd Font";
    monospace = "JetBrainsMono Nerd Font Mono";
  };

  browserSizes = {
    variable = 16;
    monospace = 13;
  };

  langPrefs = lib.concatMapStrings (
    lang:
    lib.concatStringsSep "\n" (
      lib.mapAttrsToList (
        generic: font:
        ''clearPref("font.name.${generic}.${lang}"); pref("font.name.${generic}.${lang}", "${font}");''
      ) browserFonts
      ++ lib.mapAttrsToList (
        generic: size:
        ''clearPref("font.size.${generic}.${lang}"); pref("font.size.${generic}.${lang}", ${toString size});''
      ) browserSizes
      ++ [
        ''clearPref("font.minimum-size.${lang}"); pref("font.minimum-size.${lang}", 0);''
      ]
    )
    + "\n"
  ) [ "x-western" "x-unicode" ];

  librewolf = pkgs.librewolf.override {
    extraPrefs = ''
      clearPref("browser.display.use_document_fonts"); pref("browser.display.use_document_fonts", 1);
    '' + langPrefs;
  };
in
{
  environment.systemPackages = [ librewolf ];
}
