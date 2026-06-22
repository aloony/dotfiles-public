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
    name = "syncthing";

    home = {
      services.syncthing.enable = true;

      home.packages = with pkgs; [
        # syncthing
      ];
    };
  }
