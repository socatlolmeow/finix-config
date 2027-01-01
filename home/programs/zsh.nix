{ config, pkgs, ... }:
let
  c = config.lib.stylix.colors.withHashtag;
in
{
  home.packages = with pkgs; [
    fzf # ctrl r history search
    less # .zprofile passes GNU less options
    zsh-syntax-highlighting
  ];

  home.file.".zshenv".source = ../zsh/.zshenv;

  realFiles = {
    "zsh/.zshrc".source = ../zsh/.zshrc;
    "zsh/.zprofile".source = ../zsh/.zprofile;
    "zsh/alias".source = ../zsh/alias;

    # prompt colours, taken from the stylix theme
    "zsh/colors".text = ''
      c_icon='${c.base0C}'
      c_dir='${c.base0D}'
      c_git='${c.base0B}'
      c_dirty='${c.base09}'
      c_ok='${c.base0E}'
      c_error='${c.base08}'
      c_muted='${c.base0F}'
    '';
  };
}
