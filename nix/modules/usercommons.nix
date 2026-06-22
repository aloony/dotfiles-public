{
  config,
  lib,
  pkgs,
  globals,
  ...
}: let
  mkFeature = import ../lib/mk-feature.nix {inherit lib config globals;};
  QT_QPA_PLATFORMTHEME = "gtk3";
in
  mkFeature {
    name = "usercommons";

    # BE WARY!!!
    # There are a bunch of environments, like
    # systemd, displayManager, X11, etc..
    # some variable entries affect only some environments
    # such as this one
    # there is also environment.variables for something else.
    # also, after setting environment.sessionVariables, you must log out and log back in.
    # fucking bullshit
    # also, on a bit of a different topic, GLib ignores symlinked .desktop files in user owned directories,
    # like ~/.local/share/applications/. Fucking bullshit fuckery
    # environment.sessionVariables = {
    #   inherit QT_QPA_PLATFORMTHEME;
    #   PATH = "$HOME/.local/bin";
    # };
    environment.variables = {
      inherit QT_QPA_PLATFORMTHEME;
      PATH = "$HOME/.local/bin";
    };

    home = {
      home.username = globals.username;
      home.homeDirectory = globals.home-directory;

      xdg.configFile."rofi/config.rasi".source = ../../rofi/config.rasi;
      xdg.configFile."rofi/themes".source = ../../rofi/themes;
      xdg.configFile."pudb/pudb.cfg".source = ../../pudb/pudb.cfg;
      xdg.configFile."gitui/key_bindings.ron".source = ../../gitui/key_bindings.ron;
      xdg.configFile."direnv/direnv.toml".source = ../../direnv/direnv.toml;
      xdg.configFile."notify/provider-config.yaml".source = ../../notify/provider-config.yaml;
      xdg.configFile."youtube-tui/main.yml".source = ../../youtube-tui/main.yml;
      xdg.configFile."xonsh/rc.xsh".source = ../../xonshrc.xsh;
      xdg.configFile."templates".source = ../../templates;

      systemd.user.enable = true;
      systemd.user.sessionVariables = {
        inherit QT_QPA_PLATFORMTHEME;
      };

      home.sessionVariables = {
        inherit QT_QPA_PLATFORMTHEME;
      };

      # Default app-openers on the system
      xdg = {
        enable = true;
        mimeApps = {
          enable = true;
          defaultApplications = {
            "x-scheme-handler/http" = "brave-browser.desktop";
            "x-scheme-handler/https" = "brave-browser.desktop";
            "text/html" = "brave-browser.desktop";
            "application/xhtml+xml" = "brave-browser.desktop";
            "inode/directory" = "nemo.desktop";
            "application/x-directory" = "nemo.desktop";
          };
        };
      };

      programs.ncspot = {
        enable = true;
        settings = {
          use_nerdfont = true;
          flip_status_indicators = true;
        };
      };

      services.easyeffects = {
        enable = true;
      };

      services.dunst = {
        enable = true;
        settings = {
          urgency_normal = {
            background = "#232322";
            foreground = "#858484";
          };
        };
      };

      # vcs
      programs.git = {
        enable = true;
        settings = {
          user = {
            email = globals.vcs.email;
            name = globals.vcs.username;
          };
          push.default = globals.vcs.push_default;
          init.defaultBranch = globals.vcs.default_branch;
          push.autoSetupRemote = globals.vcs.auto_setup_remote;
        };
      };

      # Turned off untill i get to it, why waste space if im not using it?
      # programs.jujutsu = {
      #   enable = true;
      #   settings = {
      #     user = {
      #       email = globals.vcs.email;
      #       name = globals.vcs.username;
      #     };
      #   };
      # };

      programs.direnv = {
        # auto-source .env, use flake on moving into a dir
        enable = true;
        nix-direnv.enable = true; # adds caching for flakes
      };

      programs.yt-dlp = {
        enable = true;
      };

      home.packages = with pkgs; [
        spotify
        brave # browser
        trash-cli # safe replacement for rm
        fzf # fuzzy finder
        entr # command runner like watchdog, upon file changes
        fd # better 'find' command
        eza # better ls command
        zoxide # better cd
        # yazi # in-terminal file manager
        # hyperfine # benchmarking cli
        # bacon # background rust code checker
        # ripgrep # better grep
        ripgrep-all # the same as rg, but also searches inside zip's, pdf's, etc..
        fselect # sql-like search for files
        nemo # file manager
        brightnessctl # Regulate monitor brightness, requires user in video group
        bat
        obs-studio
        # ascii-cinema # terminal video capture, not yet available
        # anki # anki cards for learning languages
        libreoffice
        libnotify # notifications
        rofi # app launcher
        sd # replacement for sed
        # arandr # monitor managing gui tool
        uv # a proper python dependancy manager and environment handler
        # postgresql_17
        # valgrind # debugging and profiling tool suite
        # clickhouse # clickhouse server and client
        tor-browser
        # parted # disk/partition cli
        # cryptsetup # encrypt disk
        # visidata # viewer for tabular data (xlsx, csv, etc..)
        # foliate # epub reader
        ascii # remind myself ascii table in case i forget
        cargo-info # view crates.io info of a crate by 'cargo info phf'
        xh # curl analog
        tree
        tldr # user-friendly help on a command
        # w3m # text-based browser
        telegram-desktop
        # discord-ptb

        # rusty-man # manpages for rust
        # tokei # count lines of code in a project # TODO: replace this
        # wiki-tui # wiki in terminal
        just # a better make, as in Makefile
        # mask # markdown powered make/just, documentation and ci in one place
        # presenterm # slideshow tool

        cargo # Rust’s build tool & package manager
        ruff # for testing, also a python debug dependency
        # rustfmt # rust formatter
        clippy # another rust formatter
        rustc # The Rust compiler
        rust-analyzer # the analyzer
        gnumake # make
        # pgcli # postgres cli
        feh
        xclip
        nodejs
        python313
        uv

        # lsps
        python3Packages.python-lsp-ruff
        python3Packages.python-lsp-black
        python3Packages.jedi-language-server
        python3Packages.python-lsp-server
        python3Packages.pudb # python interactive debugger
        pyright # python lsp
        nil # Nix lsp
        nixd # Another nix lsp, the better one it seems
        alejandra # nix formatter
        yaml-language-server
        fish-lsp # lsp for fish shell
        bash-language-server
        docker-compose-language-service # for some reason its called service, not server, its just lsp
        dockerfile-language-server
        # typescript-language-server
        taplo # toml lsp
        marksman # markdown lsp
        markdown-oxide # obsidian-like lsp
        # superhtml # html lsp
        vscode-langservers-extracted # html lsp

        xev # input device debugging, mouse, keyboard, etc..
        mpv # video and audio player
        xwininfo # x11 window info
        xdotool # script input from devices
        # codecrafters-cli # Cli for codecrafters
        gitui # ui for git
        lazygit
        ffmpeg
        # jujutsu # better git
        enca # encoding toolkit
        # ghidra # reverse engineering

        # man pages for stuff
        man-pages
        man-pages-posix

        devenv # dev environments for languages like python, rust

        gcc # gnu compiler collection
        clang-tools # clangd
        lldb # c debugger
        # godot # game engine
        blockbench # like blender but for low-polly
        ngrok
        dbeaver-bin
        nix-index # also contains nix-locate, used to locate files in nix store
        nix-search # to search nix channel for packages
        postman
        appium-inspector
        glow
        notify # go notifier into discord, telegram, etc..
        code-cursor-fhs
        youtube-tui
        element-desktop
        yank
        xsel
        chromium
        fastfetch
        anydesk
        krita
        ghidra
        teams-for-linux
        lua
        lua-language-server
        watchexec
        bubblewrap
        socat
        typescript-language-server
      ];

      home.stateVersion = globals.state-version;
    };
  }
