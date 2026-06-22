{
  config,
  lib,
  pkgs,
  globals,
  nixpkgs,
  ...
}: let
  mkFeature = import ../lib/mk-feature.nix {inherit lib config globals;};
in
  mkFeature {
    name = "systemcommons";

    # Virtualization
    programs.virt-manager.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;
    virtualisation.libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        swtpm.enable = true;
      };
    };

    nix.nixPath = ["nixpkgs=${nixpkgs}"];

    # Systemd service that kills processes that overuse memory
    systemd.oomd.enable = true;

    nix.settings.trusted-users = ["root" "yourname"];
    nixpkgs.config.allowUnfree = true;
    home-manager.useGlobalPkgs = true;
    home-manager.backupFileExtension =
      builtins.formatTime "%Y-%m-%d_%H-%M-%S" builtins.currentTime + ".hm-backup";

    nix.settings.experimental-features = ["nix-command" "flakes"]; # enable flakes
    nix.gc = {
      # garbage collection
      automatic = true;
      dates = "daily";
      options = "--delete-older-than 7d";
    };

    boot.kernelPackages = pkgs.linuxPackages_6_18;
    boot.kernelParams = ["mem_sleep_default=deep"];
    powerManagement.enable = true; # enable sleep, suspend, etc

    # Dont ask for password when executing sudo
    security.sudo.extraConfig = ''
      Defaults:yourname !authenticate
    '';

    # SSH settings
    services.openssh.enable = true;
    services.openssh.settings.PasswordAuthentication = false;
    services.openssh.settings.PubkeyAuthentication = true;
    services.openssh.settings.PermitRootLogin = "no";

    # Follow deafult system layout and language form X11/Wayland in Virtual Console (Ctrl + Alt + F1..=F6)
    console.useXkbConfig = true;

    # Boot Loader settings
    boot.loader.systemd-boot.enable = true; # or grub
    boot.loader.efi.canTouchEfiVariables = true;

    # Networking
    networking.networkmanager.enable = true;
    networking.hostName = globals.hostname;

    # Timezone
    time.timeZone = "Europe/Belgrade";

    # Lact; AMD and NVIDIA control panel
    services.lact = {
      enable = true;
    };

    services.acpid.enable = true; # listens for ACPI events (power button press, lid close, etc.)
    services.dbus.enable = true; # for desktop environment
    virtualisation.docker.enable = true; # enable and setup docker as a systemd service
    hardware.bluetooth = {
      enable = true;
      settings = {
        General = {
          # Shows battery charge of connected devices on supported
          # Bluetooth adapters. Defaults to 'false'.
          Experimental = true;
          # When enabled other devices can connect faster to us, however
          # the tradeoff is increased power consumption. Defaults to
          # 'false'.
          FastConnectable = true;
        };
      };
    };

    users.mutableUsers = false; # keep users managed only in the config
    users.users.${globals.username} = {
      isNormalUser = true;
      extraGroups = ["wheel" "docker" "bluetooth" "video" "libvirtd"];
      # shell = pkgs.fish; # set shell from a shell module
      # Generate your own with: mkpasswd -m yescrypt
      # (or use hashedPasswordFile to keep it out of the repo entirely).
      hashedPassword = "<your-yescrypt-hash>";
    };

    # Disable direct login as root, now its only possible via sudo
    users.users.root = {
      hashedPassword = "*";
    };

    system.stateVersion = globals.state-version;

    environment.systemPackages = with pkgs; [
      evtest # input device keypress tester, analog of xev
      perf # perfomance measuring
      jq # json formatter
      acpi
      git
      curl
      wget
      file
      lsof
      strace
      usbutils
      pciutils
      which
      ncdu
      dust
      bat
      btop
      netcat
      iputils
      # bind # idk why i needed this, removed for now
      nmap
      iperf3

      # Compression/Archive Extraction packages
      gnutar
      gzip
      bzip2
      xz
      zstd
      zip
      unzip
      p7zip

      # Icons
      libdbusmenu
      libappindicator

      glib # UI library written in C. Used in GNOME, Rust:Tauri
      virt-manager
      swtpm
    ];
  }
