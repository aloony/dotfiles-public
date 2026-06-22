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
    name = "bat";

    home = {
      programs.bat = {
        enable = true;
        config = {
          paging = "auto";
          style = "numbers,changes,grid";
        };
      };
    };
  }
