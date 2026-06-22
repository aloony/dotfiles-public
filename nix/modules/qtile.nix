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
    name = "qtile";

    services.xserver.windowManager.qtile.enable = true; # also installs qtile
    home = {
      # Wallust
      programs.wallust.enable = true; # app to change system theme
      xdg.configFile."wallust/wallust.toml".source = ../../wallust/wallust.toml;
      # xdg.configFile."wallust/templates".source = ../../wallust/templates;

      xdg.configFile."qtile".source = ../../qtile;
      home.packages = with pkgs; [
        nitrogen # x11 wallpaper setter
      ];
    };
  }
