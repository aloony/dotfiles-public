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
    name = "claude-sandbox";

    home = {
      home.file.".local/share/claude-sandbox".source = ../../claude/sandbox;
    };
  }
