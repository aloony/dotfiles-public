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
    name = "audio";

    security.rtkit.enable = true; # realtime scheduling for audio
    services.pipewire = {
      enable = true;
      wireplumber.enable = true;
      audio.enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;
    };

    services.blueman.enable = true; # enables bluetooth services and apps
    environment.systemPackages = with pkgs; [
      pavucontrol
      pamixer
    ];

    home = {
      services.mpris-proxy.enable = true;
      services.dunst.settings = {
        # disable ugly notifications for blueman
        blueman = {
          appname = "blueman";
          format = "";
        };
      };
    };
  }
