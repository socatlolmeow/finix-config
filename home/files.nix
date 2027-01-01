{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib) mkOption types;

  fileModule = {
    options = {
      text = mkOption {
        type = types.nullOr types.lines;
        default = null;
        description = "Contents of the file.";
      };
      source = mkOption {
        type = types.nullOr types.path;
        default = null;
        description = "Copy this path instead of using `text`.";
      };
      executable = mkOption {
        type = types.bool;
        default = false;
      };
    };
  };

  files = config.realFiles;

  storePath =
    name: f:
    if f.source != null then f.source else pkgs.writeText (baseNameOf name) f.text;

  install = name: f: ''
    dest="$cfg"/${lib.escapeShellArg name}
    parent="$(dirname "$dest")"
    if [ -L "$parent" ]; then $DRY_RUN_CMD rm "$parent"; fi
    $DRY_RUN_CMD mkdir -p "$parent"
    $DRY_RUN_CMD rm -f "$dest"
    $DRY_RUN_CMD install -m ${if f.executable then "755" else "644"} ${storePath name f} "$dest"
  '';
in
{
  options.realFiles = mkOption {
    type = types.attrsOf (types.submodule fileModule);
    default = { };
    description = "Files copied (not symlinked) into ~/.config, keyed by relative path.";
  };

  config = {
    assertions = lib.mapAttrsToList (name: f: {
      assertion = (f.text != null) != (f.source != null);
      message = "realFiles.\"${name}\": set exactly one of `text` or `source`.";
    }) files;

    home.activation.realFiles = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      cfg="${config.xdg.configHome}"
      ${lib.concatStringsSep "\n" (lib.mapAttrsToList install files)}
    '';
  };
}
