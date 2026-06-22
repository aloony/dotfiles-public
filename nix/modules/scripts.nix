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
    name = "scripts";
    description = "Custom made scripts";

    home = {
      home.file.".local/bin/bconn".source = ../../scripts/bluetooth-connect/main.py;
      home.file.".local/bin/hibernate".source = ../../scripts/suspend/main.py;
      home.file.".local/bin/lt".source = ../../scripts/set_qtile_layout.py;
      home.file.".local/bin/claude-wipe".source = ../../scripts/claude-wipe/main.py;
    };
  }
