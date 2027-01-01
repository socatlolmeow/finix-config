{ ... }:

{
  realFiles = {
    "xdg-desktop-portal/portals.conf".text = ''
      [preferred]
      default=gtk
      org.freedesktop.impl.portal.ScreenCast=wlr
      org.freedesktop.impl.portal.Screenshot=wlr
      org.freedesktop.impl.portal.Secret=gnome-keyring
    '';

    "xdg-desktop-portal-wlr/config".text = ''
      [screencast]
      chooser_type=dmenu
      chooser_cmd=rofi -dmenu -p screen
    '';
  };
}
