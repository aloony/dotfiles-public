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
    name = "fonts";
    description = "Font settings";

    fonts.packages = [] ++ builtins.filter lib.attrsets.isDerivation (builtins.attrValues pkgs.nerd-fonts);
  }
