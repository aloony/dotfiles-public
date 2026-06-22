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
    name = "ssh-notify";

    home = {
      home.file.".ssh/rc".source = ../../ssh/sshrc;
    };
  }
