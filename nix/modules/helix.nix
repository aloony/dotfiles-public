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
    name = "helix";

    home = {
      home.sessionVariables = {
        EDITOR = "hx";
        VISUAL = "hx";
      };

      xdg.configFile."helix".source = ../../helix;
      programs.helix = {
        enable = true;
        defaultEditor = true;
      };

      xdg.configFile."sqlfluff/.sqlfluff".source = ../../sqlfluff/.sqlfluff;
      home.packages = with pkgs; [
        # add lsp's
        sqlfluff # sql formatter, linter
      ];
    };
  }
