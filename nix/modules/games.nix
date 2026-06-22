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
    name = "games";

    users.users.${globals.username}.extraGroups = ["gamemode"];
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
      dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
      localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
    };
    programs.gamemode.enable = true;
    environment.systemPackages = with pkgs; [
      steam
      gamemode # gaming tweaks for perfomance, user must be added to the group
    ];

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
      package = pkgs.mesa;
      extraPackages = with pkgs; [
        vulkan-tools
        vulkan-validation-layers
        rocmPackages.clr.icd
      ];
    };

    home = {
      programs.mangohud = {
        enable = true;
        settings = {
          proc_vram = true;
          procmem = true;
        };
      };
      home.packages = with pkgs; [
        mangohud # gaming perfomance overlay
        lutris # game launcher like steam, battle.net
      ];
    };
  }
