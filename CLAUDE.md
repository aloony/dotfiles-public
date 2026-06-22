# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

Personal dotfiles + NixOS/home-manager system configuration. It is cloned to `~/dotfiles` on the target machines. Two parts coexist:

- **`nix/`** — the actual NixOS flake that builds the two host configurations.
- **Root-level config dirs** (`alacritty/`, `qtile/`, `fish/`, `helix/`, `picom/`, `rofi/`, `wallust/`, `gitui/`, `ssh/`, `scripts/`, …) — raw dotfile contents that the Nix modules point at via relative paths like `../../alacritty/alacritty.toml`. Edit these to change program config; they are deployed through Nix, not symlinked by hand.

## Applying changes

The flake lives in the `nix/` subdirectory (not repo root). Rebuild after editing Nix or any config dir:

```
sudo nixos-rebuild switch --flake ~/dotfiles/nix#<hostname>   # <hostname> = desktop | laptop
```

There is also a shell alias `nrs` (xonsh) / `nrs` function (fish) that runs the above with the current `hostname`.

The root-level `devenv.nix` / `.envrc` is a *separate* `devenv` shell (provides `python3Packages.qtile`) for iterating on the qtile config locally — it is unrelated to the system flake. `templates/devenv-python/` is a scaffold for new Python devenv projects.

## Flake architecture (`nix/`)

`flake.nix` defines `nixosConfigurations.desktop` and `nixosConfigurations.laptop`. Both are built from the same ingredients:

1. home-manager as a NixOS module (config is managed inline, not as a standalone HM flake).
2. A per-host `*-hardware-configuration.nix`.
3. A **feature-flags module** (`flags`) that toggles `config.features.<name>.enable` for every module. Per-host variants override flags with `lib.mkForce` (e.g. desktop disables `laptop`, laptop disables `games`).
4. Every module file in `./modules` (aggregated by `modules/default.nix`, which controls import order — commons first, `laptop.nix` last).

`globals` (system, username `yourname`, state-version, VCS settings) is threaded to every module via `specialArgs`.

## The feature-module pattern

Each file in `nix/modules/*.nix` defines one feature and follows the same shape:

```nix
{ config, lib, pkgs, globals, ... }:
let mkFeature = import ../lib/mk-feature.nix { inherit lib config globals; };
in mkFeature {
  name = "alacritty";              # creates options.features.alacritty.enable
  description = "...";             # optional
  # system-level config goes at the top level:
  services.xserver.windowManager.qtile.enable = true;
  # home-manager config goes under `home`:
  home = {
    xdg.configFile."alacritty/alacritty.toml".source = ../../alacritty/alacritty.toml;
    programs.alacritty.enable = true;
  };
}
```

`nix/lib/mk-feature.nix` is the key abstraction: it wraps the attrset into a module that (a) declares an `enable` option gated on the feature flag, (b) splits everything *except* `home` into system config, and (c) nests the `home` attrset under `home-manager.users.${globals.username}`. So when adding a feature: create `nix/modules/<name>.nix` using `mkFeature`, add it to `modules/default.nix`, and enable it in the `flags` module in `flake.nix`.

## Scripts

`scripts/` holds standalone Python/fish scripts. `nix/modules/scripts.nix` installs them into `~/.local/bin` under short names (e.g. `scripts/bluetooth-connect/main.py` → `bconn`, `suspend/main.py` → `hibernate`, `set_qtile_layout.py` → `lt`). Add new scripts there to expose them on `PATH`.
