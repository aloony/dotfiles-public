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
    name = "fish";

    users.users.${globals.username}.shell = pkgs.fish;
    programs.fish.enable = true;
    home = {
      # The reason why we dont simply replace the config.fish file is because
      # fish autogenerates it for sourcing session vars and other stuff
      xdg.configFile."fish/modules".source = ../../fish/modules;
      programs.fish = {
        enable = true;
        shellInit = builtins.readFile ../../fish/config.fish;
        plugins = [
          # fisher plugin manager
          {
            name = "fisher";
            src = pkgs.fetchFromGitHub {
              owner = "jorgebucaran";
              repo = "fisher";
              rev = "4.4.5";
              sha256 = "sha256-VC8LMjwIvF6oG8ZVtFQvo2mGdyAzQyluAGBoK8N2/QM=";
            };
          }
          # bass plugin for fish
          {
            name = "bass";
            src = pkgs.fetchFromGitHub {
              owner = "edc";
              repo = "bass";
              rev = "master";
              sha256 = "sha256-3d/qL+hovNA4VMWZ0n1L+dSM1lcz7P5CQJyy+/8exTc=";
            };
          }
        ];
      };
    };
  }
