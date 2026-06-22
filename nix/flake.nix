{
  description = "System + HM configurations";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    ...
  }: let
    vcs_settings = {
      # version control system values. git, jujutsu, ...
      username = "yourname";
      email = "you@example.com";
      push_default = "current";
      auto_setup_remote = true;
      default_branch = "master";
    };
    globals = rec {
      # global settings
      system = "x86_64-linux";
      username = "yourname";
      state-version = "24.11"; # DONT CHANGE
      home-directory = "/home/${username}";

      # other settings
      vcs = vcs_settings;
    };

    # ✅ flags is now a function module
    flags = {config, ...}: {
      config.features = {
        theme.enable = true;
        scripts.enable = true;
        systemcommons.enable = true;
        redshift.enable = true;
        usercommons.enable = true;
        fonts.enable = true;
        vim-fallback.enable = true;
        syncthing.enable = true;
        picom.enable = true;
        audio.enable = true;
        flameshot.enable = true;
        games.enable = true;
        x11.enable = true;
        gdb.enable = true;
        bat.enable = true;
        helix.enable = true;
        fish.enable = true;
        qtile.enable = true;
        ssh-notify.enable = true;
        ssh-home.enable = true;
        alacritty.enable = true;
        laptop.enable = true;
        music-composing.enable = true;
        claude-sandbox.enable = true;
      };
    };

    # Desktop
    desktopGlobals = globals // {hostname = "desktop";};
    desktopFlags = {
      config,
      lib,
      ...
    }: {
      imports = [flags];
      config.features.laptop.enable = lib.mkForce false;
    };

    # Laptop
    laptopGlobals = globals // {hostname = "laptop";};
    laptopFlags = {
      config,
      lib,
      ...
    }: {
      imports = [flags];
      config.features.games.enable = lib.mkForce false;
    };
  in {
    nixosConfigurations.${desktopGlobals.hostname} = nixpkgs.lib.nixosSystem {
      inherit (desktopGlobals) system;
      modules =
        [
          (import "${home-manager}/nixos")
          (import ./modules/desktop-hardware-configuration.nix)
          desktopFlags
        ]
        ++ import ./modules;
      specialArgs = {
        globals = desktopGlobals;
        inherit nixpkgs;
      };
    };

    nixosConfigurations.${laptopGlobals.hostname} = nixpkgs.lib.nixosSystem {
      inherit (laptopGlobals) system;
      modules =
        [
          (import "${home-manager}/nixos")
          (import ./modules/laptop-hardware-configuration.nix)
          laptopFlags
        ]
        ++ import ./modules;
      specialArgs = {
        globals = laptopGlobals;
        inherit nixpkgs;
      };
    };
  };
}
