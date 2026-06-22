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
    name = "redshift";

    services.geoclue2.enable = true;
    home = {
      services.redshift = {
        enable = true;
        provider = "geoclue2";
        temperature.night = 3500;
      };
    };
  }
