[
  # Commons first, allow them be overwriten if need be
  ./systemcommons.nix
  ./usercommons.nix
  ./fonts.nix

  # Apps and individual configs
  ./vim-fallback.nix
  ./syncthing.nix
  ./picom.nix
  ./audio.nix
  ./flameshot.nix
  ./games.nix
  ./scripts.nix
  ./redshift.nix
  ./x11.nix
  ./music-composing.nix
  ./gdb.nix
  ./bat.nix
  ./x11.nix
  ./helix.nix
  ./fish.nix
  ./qtile.nix
  ./ssh-notify.nix
  ./ssh-home.nix
  ./alacritty.nix
  ./theme.nix
  ./claude-sandbox.nix

  # Must be last
  ./laptop.nix
]
