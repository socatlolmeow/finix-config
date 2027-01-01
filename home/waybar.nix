# waybar: a dwm-style bar with colors from the active Stylix base16 scheme.
# Uses Waybar's native mango modules (one shared compositor IPC connection)
# instead of spawning a watcher script per tag, so switching tags stays cheap.
{ config, lib, pkgs, ... }:

let
  c = config.lib.stylix.colors.withHashtag;

  # catloop.sh and the Waycat font
  waycat = pkgs.fetchFromGitHub {
    owner = "CarloCattano";
    repo = "waycat";
    rev = "423a59c29accc0f73cf0f35cf2f823081fa26184";
    hash = "sha256-2hOonyf61aVXq5iDxJAjQ8GLevtbm6LjPLR5FmYKXa4=";
  };

  # upstream's cat is too fast: seconds per frame, u is CPU load from 0 to 1
  catloop = pkgs.runCommand "catloop.sh" { } ''
    substitute ${waycat}/catloop.sh $out \
      --replace-fail '1 / (4 + (u * 100))' '1 / (2 + (u * 15))'
  '';

  barConfig = {
    layer = "top";
    position = "top";
    height = 24;
    spacing = 0;
    no-center = true;
    expand-left = true;

    # dwm order: tags, layout symbol, focused window title, then status right-aligned
    modules-left = [
      "mango/workspaces"
      "mango/layout"
      "mango/window"
    ];
    modules-right = [
      "mpris" "custom/sep"
      "custom/cpucat" "custom/sep"
      "wireplumber" "custom/sep"
      "cpu" "custom/sep"
      "memory" "custom/sep"
      "disk" "custom/sep"
      "clock" "tray"
    ];

    "mango/workspaces" = {
      format = "{index}";
      on-click = "activate";
      tooltip = false;
    };
    "mango/layout" = {
      format = "{symbol}";
      "format-T" = "[]=";
      "format-M" = "[M]";
      "format-K" = "[D]";
      "format-DW" = "[\\]";
      on-click = "mmsg dispatch switch_layout";
      tooltip = false;
    };
    "mango/window" = {
      format = "{title}";
      expand = true;
      align = 0;
      max-length = 120;
      tooltip = false;
    };

    "custom/cpucat".exec = "~/.config/waybar/scripts/catloop.sh";
    "custom/sep" = {
      format = ''<span foreground="${c.base03}">/</span>'';
      interval = "once";
      tooltip = false;
    };
    mpris = {
      format = " {artist} - {title}";
      format-paused = " {artist} - {title}";
      max-length = 45;
      player = "drift";
    };
    wireplumber = {
      format = "{icon} {volume}%";
      format-muted = "";
      format-icons = [ "" "" "" ];
      on-click = "pavucontrol";
    };
    cpu = {
      format = " {usage}%";
      tooltip = false;
    };
    memory.format = "󰍛 {used:.2f}GiB";
    disk = {
      interval = 5;
      paths = [ "/" ];
      format = " {free}";
    };
    clock = {
      format = " {:%H:%M}";
      format-alt = " {:%Y-%m-%d}";
      tooltip = false;
    };
    tray = {
      icon-size = 16;
      spacing = 0;
    };
  };
in
{
  home.packages = [
    pkgs.waybar
    pkgs.nerd-fonts.jetbrains-mono
    pkgs.bc # used by catloop.sh
  ];

  xdg.dataFile."fonts/Waycat.ttf".source = "${waycat}/fonts/Waycat.ttf";

  realFiles = {
    "waybar/scripts/catloop.sh" = {
      source = catloop;
      executable = true;
    };

    "waybar/config.jsonc".text = builtins.toJSON barConfig;

    "waybar/style.css".text = ''
      @define-color bg    ${c.base00};
      @define-color fg    ${c.base05};
      @define-color selbg ${c.base0D};
      @define-color selfg ${c.base00};

      * {
          font-family: "JetBrainsMono Nerd Font", monospace;
          font-size: 14px;
          font-weight: normal;
          border: none;
          border-radius: 0;
          box-shadow: none;
          text-shadow: none;
          min-height: 0;
          min-width: 0;
          margin: 0;
          padding: 0;
      }

      window#waybar {
          background-color: @bg;
          color: @fg;
      }

      #workspaces button {
          background-color: transparent;
          color: @fg;
          padding: 0 8px;
          margin: 0;
          border: none;
          border-radius: 0;
          box-shadow: none;
          background-repeat: no-repeat;

          /* dwm's occupancy square: 4x4 hollow box at (1,1) */
          background-image: linear-gradient(@bg, @bg), linear-gradient(@fg, @fg);
          background-size: 2px 2px, 4px 4px;
          background-position: 2px 2px, 1px 1px;
      }
      #workspaces button:hover {
          border: none;
          box-shadow: none;
      }
      #workspaces button.empty {
          background-image: none;
      }

      /* selected tag: highlighted text instead of a background block */
      #workspaces button.active {
          background-color: transparent;
          color: @selbg;
          background-image: linear-gradient(@bg, @bg), linear-gradient(@selbg, @selbg);
      }
      #workspaces button.active.empty {
          background-image: none;
      }

      /* focused window's tag on the focused monitor: filled square */
      #workspaces button.active.current_output {
          background-image: linear-gradient(@selbg, @selbg);
      }
      #workspaces button.active.current_output.empty {
          background-image: none;
      }

      /* urgent tag, inverted SchemeNorm */
      #workspaces button.urgent {
          background-color: @fg;
          color: @bg;
          background-image: linear-gradient(@fg, @fg), linear-gradient(@bg, @bg);
      }
      #workspaces button.urgent.empty {
          background-image: none;
      }

      /* urgent selected tag, inverted SchemeSel */
      #workspaces button.active.urgent {
          background-color: @selfg;
          color: @selbg;
          background-image: linear-gradient(@selfg, @selfg), linear-gradient(@selbg, @selbg);
      }
      #workspaces button.active.urgent.empty {
          background-image: none;
      }
      #workspaces button.active.urgent.current_output {
          background-image: linear-gradient(@selbg, @selbg);
      }
      #workspaces button.active.urgent.current_output.empty {
          background-image: none;
      }

      #layout, #window {
          padding: 0 8px;
      }

      /* dwm draws the focused window title in SchemeSel, filling the bar */
      #window {
          background-color: @selbg;
          color: @selfg;
      }

      #mpris, #wireplumber, #cpu, #memory, #disk, #clock {
          padding: 0 5px;
      }
      #custom-sep {
          padding: 0 3px;
      }
      #tray {
          padding: 0 2px 0 4px;
      }

      #custom-cpucat {
          font-family: "Waycat", monospace;
          font-size: 17px;
          color: @selbg;
          padding: 0 4px;
      }
    '';
  };
}
