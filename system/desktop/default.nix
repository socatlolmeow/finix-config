{
  config,
  lib,
  pkgs,
  modules,
  ...
}:

let
  greeterTheme = lib.concatStringsSep ";" [
    "border=blue"
    "text=gray"
    "prompt=cyan"
    "time=cyan"
    "action=blue"
    "button=blue"
    "container=black"
    "input=white"
  ];

  # Runs inside the D-Bus session: hands the daemon that PAM unlocked over to it
  mangoWithKeyring = pkgs.writeShellScript "mango-with-keyring" ''
    eval "$(${pkgs.gnome-keyring}/bin/gnome-keyring-daemon --start --components=secrets)"
    export GNOME_KEYRING_CONTROL
    exec ${lib.getExe config.programs.mango.package}
  '';

  session = pkgs.writeShellScript "mango-session" ''
    hm="$HOME/.nix-profile"

    if [ -e "$hm/etc/profile.d/hm-session-vars.sh" ]; then
      . "$hm/etc/profile.d/hm-session-vars.sh"
    fi

    export PATH="$hm/bin:$PATH"

    export XDG_DATA_DIRS="$hm/share:''${XDG_DATA_DIRS:-/run/current-system/sw/share}:${pkgs.dconf}/share"
    export GIO_EXTRA_MODULES="${pkgs.dconf.lib}/lib/gio/modules''${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}"

    # Set before dbus-run-session so D-Bus activated portals inherit them
    export XDG_CURRENT_DESKTOP=mango
    export XDG_SESSION_DESKTOP=mango
    export XDG_SESSION_TYPE=wayland

    export ADW_DEBUG_COLOR_SCHEME=prefer-dark
    export NO_AT_BRIDGE=1

    exec ${pkgs.dbus}/bin/dbus-run-session -- ${mangoWithKeyring}
  '';
in
{
  imports = [
    modules.dconf
    modules.gnome-keyring
    modules.greetd
    modules.mango
    ./fonts.nix
  ];

  xdg = {
    icons.enable = true;
    mime.enable = true;

    portal = {
      enable = true;
      portals = [
        pkgs.gnome-keyring
        pkgs.xdg-desktop-portal-wlr # screencast and screenshot
        pkgs.xdg-desktop-portal-gtk
      ];
    };
  };

  # Unlock the login keyring with the password typed into tuigreet.
  # These lines are merged around finix's own greetd PAM rules.
  security.pam.services.greetd.text = lib.mkMerge [
    (lib.mkBefore ''
      auth requisite pam_unix.so likeauth nullok
      auth optional ${pkgs.gnome-keyring}/lib/security/pam_gnome_keyring.so
    '')
    (lib.mkAfter ''
      session optional ${pkgs.gnome-keyring}/lib/security/pam_gnome_keyring.so auto_start
    '')
  ];

  programs = {
    dconf.enable = true;
    gnome-keyring.enable = true;
  };

  services = {
    seatd.enable = true;

    greetd = {
      enable = true;

      settings.default_session.command = lib.concatStringsSep " " [
        (lib.getExe pkgs.tuigreet)
        "--time"
        "--asterisks"
        "--theme '${greeterTheme}'"
        "--cmd ${session}"
      ];
    };
  };

  environment.systemPackages = with pkgs; [
    tuigreet
    xdg-utils
  ];
}
