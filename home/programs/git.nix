{ ... }:

let
  vars = import ../../vars.nix;
in
{
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = vars.gitName;
        email = vars.email;
      };

      init.defaultBranch = "main";
    };
  };
}
