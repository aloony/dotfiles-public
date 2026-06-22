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
    name = "vim-fallback";
    description = "Vim as fallback editor";

    environment.variables.EDITOR = "vim";
    environment.variables.VISUAL = "vim";

    environment.systemPackages = with pkgs; [
      vim
    ];
  }
