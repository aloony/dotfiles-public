{
  config,
  lib,
  pkgs,
  globals,
  ...
}: let
  mkFeature = import ../lib/mk-feature.nix {inherit lib config globals;};
in
  mkFeature {
    name = "gdb";

    home = {
      home.file.".gdbinit".source = ../../.gdbinit;
      home.packages = with pkgs; [
        gdb # debugger
        # add rust's version of gdb
      ];
    };
  }
