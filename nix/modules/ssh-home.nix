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
    name = "ssh-home";

    home = {
      programs.ssh = {
        enable = true;
        enableDefaultConfig = false; # prevents a future deprecation warning
        matchBlocks = {
          "github.com" = {
            hostname = "github.com";
            user = "git";
            identityFile = "${globals.home-directory}/.ssh/github";
            identitiesOnly = true;
          };
          "*" = {
            # Don't forward authentication agent by default (safer).
            forwardAgent = false;

            # Disable X11 forwarding unless you explicitly need it.
            forwardX11 = false;

            # Reuse existing connections to speed up multiple SSH sessions.
            controlMaster = "auto";
            controlPath = "${globals.home-directory}/.ssh/control-%r@%h:%p";
            controlPersist = "10m";

            # Keep connections alive (helps with flaky networks).
            serverAliveInterval = 60;
            serverAliveCountMax = 3;
          };
        };
      };

      services.ssh-agent = {
        enable = true;
      };
    };
  }
