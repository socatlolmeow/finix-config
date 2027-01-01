# librewolf: plain userChrome.css for the existing profile
# (~/.config/librewolf/librewolf/lb7u0d8y.default, LibreWolf uses XDG paths).
{ config, ... }:

let
  c = config.lib.stylix.colors.withHashtag;
in
{
  realFiles."librewolf/librewolf/lb7u0d8y.default/chrome/userChrome.css".text = ''
    #navigator-toolbox, #nav-bar { background: ${c.base00} !important; color: ${c.base05} !important; }
    #urlbar-background { background: ${c.base01} !important; }

    #TabsToolbar { display: none !important; }
    #sidebar-panel-header { display: none !important; }
    #sidebar-box { padding-inline-start: 0px !important; }

    * { border-radius: 0px !important; }

    :root, menupopup, panel, tooltip { font-family: "JetBrainsMono Nerd Font" !important; }
  '';
}
