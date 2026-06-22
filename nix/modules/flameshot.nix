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
    name = "flameshot";

    home = {
      services.flameshot = {
        enable = true;
        settings = {
          General = {
            savePath = "${globals.home-directory}/Screenshots";
            saveAsFileExtension = ".png";
            disabledTrayIcon = true;
          };
        };
      };

      home.packages = with pkgs; [
        flameshot
      ];
    };
  }
