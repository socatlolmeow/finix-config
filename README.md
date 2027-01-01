# <img src="https://raw.githubusercontent.com/NixOS/nixos-artwork/master/logo/nix-snowflake-colours.svg" height="32" align="top"> finix-config

my desktop, declared in [finix](https://github.com/finix-community/finix). a soft pastel base16 scheme, jetbrains mono nerd font + adwaita sans, no loose dotfiles.

![finix](https://img.shields.io/badge/init-finit-5277C3?style=flat-square&logo=nixos&logoColor=white)
![theme](https://img.shields.io/badge/theme-soft%20pastels-e7b8dd?style=flat-square)
![font](https://img.shields.io/badge/font-jetbrains%20mono%20nerd%20font-89b4fa?style=flat-square)

## what i run

| | |
| :-- | :-- |
| init / system | [finix](https://github.com/finix-community/finix) |
| compositor | [mango](https://github.com/mangowm/mango) |
| bar | waybar |
| launcher | rofi |
| terminal | alacritty |
| theming | stylix |
| browser | librewolf |
| files | thunar |
| discord | nixcord |
| mono font | jetbrains mono nerd font |
| ui font | adwaita sans |

## layout

```
.
├── home/        # home-manager: mango + waybar, rofi, theme, per-app settings
├── hosts/       # per-machine hardware
└── system/      # base system, boot, hardware, desktop, packages
```

## install

the config lives in `/etc/finix`.

```sh
git clone https://github.com/socatlolmeow/finix-config /etc/finix
cd /etc/finix
# rebuild with your finix switch command
```

## theming

stylix

## license

mit
