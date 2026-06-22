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
    name = "music-composing";

    home = {
      home.packages = with pkgs; [
        # vital # music making studio like FL-studio
      ];
    };
  }
