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
    name = "theme";

    programs.dconf.enable = true;

    home = {
      home.packages = with pkgs; [
        materia-theme # material ui theme
      ];

      gtk = {
        enable = true;
        theme = {
          name = "Materia-dark";
          package = pkgs.materia-theme;
        };
      };
    };
  }
