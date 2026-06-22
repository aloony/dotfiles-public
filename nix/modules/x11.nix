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
    name = "x11";

    services.xserver = {
      enable = true;

      # Breaks my laptop
      # Should make it device-specific in case it's absence breaks desktop ;)
      # videoDrivers = [ "amdgpu" ];

      displayManager.lightdm.enable = true;
      displayManager.sessionCommands = "xset s off -dpms s noblank"; # disabling screen timeout
      autoRepeatDelay = 200; # keyboard auto repeat
      autoRepeatInterval = 35; # keyboard auto repeat
      xkb.options = "caps:none"; # disable caps
      inputClassSections = [
        ''
          Identifier "Disable middle emulation for Logitech mouse"
          MatchProduct "Logitech USB Receiver"
          MatchIsPointer "on"
          MatchDriver "libinput"
          Option "MiddleEmulation" "off"
        ''
      ];
    };

    # Auto login into the system
    services.displayManager.autoLogin = {
      enable = true;
      user = globals.username;
    };
  }
