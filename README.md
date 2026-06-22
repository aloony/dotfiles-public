# dotfiles

Personal NixOS / home-manager configuration, structured as a flake with a
feature-module pattern, plus the raw config dirs the modules point at and a
self-contained Claude Code sandbox.

This is a **public, de-personalized copy** — usernames, emails, credentials, and
private notes have been replaced with placeholders. Search for `yourname`,
`you@example.com`, and `<your-…>` and substitute your own values before building.

## Layout

```
nix/                  the NixOS flake (the centerpiece)
  flake.nix           defines nixosConfigurations.{desktop,laptop}
  lib/mk-feature.nix  the abstraction every module is built on
  modules/            one file per feature, toggled by feature flags
alacritty/ qtile/ fish/ helix/ picom/ rofi/ wallust/ gitui/ direnv/
                      raw program config, referenced by the Nix modules
scripts/              standalone Python/fish scripts installed to ~/.local/bin
templates/            devenv scaffolds for new projects
claude/sandbox/       Dockerised Claude Code sandbox (Dockerfile + compose)
claude/profiles/example/
                      a drop-in Claude Code profile (settings, CLAUDE.md, skills)
notify/               example config for a Telegram notifier
```

## The flake architecture

`flake.nix` builds two hosts (`desktop`, `laptop`) from the same ingredients:

1. home-manager as a NixOS module (managed inline, not a standalone HM flake).
2. A per-host `*-hardware-configuration.nix` (the disk UUIDs here are mine —
   regenerate yours with `nixos-generate-config`).
3. A **feature-flags module** that toggles `config.features.<name>.enable` for
   every module; per-host variants override flags with `lib.mkForce`.
4. Every file in `nix/modules/` (aggregated by `modules/default.nix`).

`globals` (system, username, state-version, VCS settings) is threaded to every
module via `specialArgs`.

### The feature-module pattern

Each `nix/modules/*.nix` defines one feature with the same shape, via
`nix/lib/mk-feature.nix`:

```nix
{ config, lib, pkgs, globals, ... }:
let mkFeature = import ../lib/mk-feature.nix { inherit lib config globals; };
in mkFeature {
  name = "alacritty";              # creates options.features.alacritty.enable
  # system-level config goes at the top level…
  home = {                         # …home-manager config goes under `home`
    xdg.configFile."alacritty/alacritty.toml".source = ../../alacritty/alacritty.toml;
    programs.alacritty.enable = true;
  };
}
```

`mkFeature` (a) declares an `enable` option gated on the feature flag,
(b) routes everything except `home` to system config, and (c) nests `home` under
`home-manager.users.${globals.username}`. To add a feature: create the module,
add it to `modules/default.nix`, enable it in the `flags` module in `flake.nix`.

## Fresh install from the NixOS minimal ISO

Installing onto a new machine from the minimal live USB. This config assumes a
**UEFI** system with **systemd-boot** (`nix/modules/systemcommons.nix`), so you
need a GPT disk with an EFI System Partition. `<hostname>` is `desktop` or
`laptop` throughout.

> ⚠️ Partitioning **erases the target disk**. Double-check the device name
> (`lsblk`) — `/dev/nvme0n1` / `/dev/sda` below are examples.

### 1. Boot the ISO and get online

```sh
# Wi-Fi (skip if on ethernet — DHCP is automatic):
sudo systemctl start wpa_supplicant
wpa_cli            # > add_network / set_network … / enable_network, or:
nmcli device wifi connect "<SSID>" password "<pass>"   # if NetworkManager is present
ping -c1 nixos.org
```

### 2. Partition, format, mount

```sh
DISK=/dev/nvme0n1                     # <-- set to your disk (lsblk)

parted "$DISK" -- mklabel gpt
parted "$DISK" -- mkpart ESP fat32 1MiB 1GiB
parted "$DISK" -- set 1 esp on
parted "$DISK" -- mkpart root ext4 1GiB 100%
# (add a swap partition here if you want one; the laptop host expects one)

# Partition suffix is "p1"/"p2" on nvme, "1"/"2" on sata — adjust:
mkfs.fat -F32 -n boot "${DISK}p1"
mkfs.ext4 -L nixos     "${DISK}p2"

mount /dev/disk/by-label/nixos /mnt
mkdir -p /mnt/boot
mount /dev/disk/by-label/boot /mnt/boot
```

### 3. Get the repo and generate hardware config

```sh
nix-shell -p git                     # minimal ISO has no git by default

# Generate hardware config for THIS machine (disk UUIDs, kernel modules):
nixos-generate-config --root /mnt    # writes /mnt/etc/nixos/hardware-configuration.nix

# Clone where it should live after reboot:
git clone <your-repo-url> /mnt/home/yourname/dotfiles
cd /mnt/home/yourname/dotfiles

# Overwrite the committed hardware config with the freshly generated one —
# the UUIDs in the repo are from a different machine and WILL NOT match:
cp /mnt/etc/nixos/hardware-configuration.nix nix/modules/<hostname>-hardware-configuration.nix
```

### 4. Make it yours (these are placeholders)

```sh
# Username + email — propagates everywhere via globals:
$EDITOR nix/flake.nix                 # vcs_settings + globals

# Login password hash — REQUIRED: mutableUsers = false, so there is no other
# way to log in. An unset placeholder = locked-out account.
nix-shell -p mkpasswd --run 'mkpasswd -m yescrypt'
$EDITOR nix/modules/systemcommons.nix # paste into users.users.<you>.hashedPassword
```

### 5. Stage the changes, then install

```sh
# CRITICAL: flakes only see git-TRACKED files. Your regenerated hardware config
# and edits are invisible to the build until staged — skip this and you install
# the wrong disk UUIDs and the placeholder password.
git add -A

nixos-install --flake /mnt/home/yourname/dotfiles/nix#<hostname>
reboot
```

### 6. After first boot

```sh
# The repo was cloned as root during install; hand it to your user:
sudo chown -R yourname:users ~/dotfiles
# Day-to-day rebuilds from here on — see below.
```

If you renamed the user from `yourname`, use that name for the clone path, the
`chown`, and `globals.username` consistently.

## Building

Day-to-day, after editing any Nix or config file:

```sh
sudo nixos-rebuild switch --flake ./nix#<hostname>   # <hostname> = desktop | laptop
```

The root-level `devenv.nix` / `.envrc` is a *separate* `devenv` shell (provides
`python3Packages.qtile`) for iterating on the qtile config locally —
unrelated to the system flake.

## Claude Code sandbox

`claude/sandbox/` runs Claude Code inside an isolated Debian container with the
repo bind-mounted, so it never touches the host. `docker-compose.yml` is driven
by these environment variables:

| Variable             | Meaning                                                        |
|----------------------|---------------------------------------------------------------|
| `UID` / `GID`        | Your host user/group ids (`id -u` / `id -g`) — for file perms |
| `CLAUDE_STATE_DIR`   | Host dir for live state + credentials (not in the repo)       |
| `CLAUDE_PROFILE_DIR` | Which profile to mount, e.g. `claude/profiles/example`         |
| `XDG_RUNTIME_DIR`    | Host runtime dir; exposes the PipeWire/Pulse socket for voice |

Example:

```sh
export UID GID
export CLAUDE_STATE_DIR=~/.local/share/claude-sandbox
export CLAUDE_PROFILE_DIR="$PWD/claude/profiles/example"
docker compose -f claude/sandbox/docker-compose.yml run --rm claude
```

The `example` profile mounts `settings.json`, `CLAUDE.md`, `todos.md`, and
`skills/` into `~/.claude`. The settings ship two `SessionStart` hooks that
surface your `todos.md` and a docs index at the start of each session. Edit
`claude/profiles/example/CLAUDE.md` to describe yourself.

## Notifications

`notify/provider-config.example.yaml` is a template for a Telegram notifier —
copy it to `provider-config.yaml` and fill in your bot token and chat id.
