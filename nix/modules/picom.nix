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
    name = "picom";
    home = {
      xdg.configFile."picom/picom.conf".source = ../../picom/picom.conf;
      services.picom = {
        enable = true;
      };
    };
  }
