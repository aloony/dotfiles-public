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
    name = "alacritty";

    home = {
      xdg.configFile."alacritty/alacritty.toml".source = ../../alacritty/alacritty.toml;
      programs.alacritty = {
        enable = true;
      };
    };
  }
