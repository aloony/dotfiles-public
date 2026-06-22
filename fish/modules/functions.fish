# functions
function multicd
    echo cd (string repeat -n (math (string length -- $argv[1]) - 1) ../)
end
abbr --add dotdot --regex '^\.\.+$' --function multicd

# enable vi mode
fish_vi_key_bindings

# swapping ls for eza
function ls
    eza $argv
end

# swapping cd for zoxide
zoxide init fish | source
function cd
    z $argv
end

function dkill --description "Kills all running docker containers"
    docker kill (docker ps -q)
end

function sudo --description "Replacement for Bash 'sudo !!' command to run last command using sudo."
    if test "$argv" = !!
        echo sudo $history[1]
        eval command sudo $history[1]
    else
        command sudo $argv
    end
end

function burnusb --description "Burns an iso onto a usb"
    sudo dd if=$argv[1] of=/dev/$argv[2] bs=4M status=progress && sync
end

# Boot into a usb
function bootusb
    if test (count $argv) -ne 1
        echo "Usage: bootusb /dev/sdX"
        return 1
    end

    set dev $argv[1]

    sudo qemu-system-x86_64-uefi \
        -enable-kvm \
        -m 3G \
        -smp 3 \
        -k en-us \
        -cpu host \
        -drive file=$dev,format=raw,if=virtio,cache=none,aio=native \
        -nic user,model=virtio,hostfwd=tcp::2222-:22,hostfwd=tcp::8080-:80,hostfwd=tcp::8000-:8000,hostfwd=tcp::5432-:5634,hostfwd=tcp::9002-:9002,hostfwd=tcp::8123-:8123,hostfwd=tcp::9001-:9001,hostfwd=tcp::5555-:5555,hostfwd=tcp::15672-:15672
end

function spv
    if test -f venv/bin/activate.fish
        source venv/bin/activate.fish
        fish_add_path venv/bin
        return
    end

    if test -f .venv/bin/activate.fish
        source .venv/bin/activate.fish
        fish_add_path venv/bin
        return
    end

    echo "❌ No Python virtual environment found for fish shell (venv or .venv)" >&2
end

function fixmonitors --description "Crutch that fixes hz and resolution on my desktop monitors"
    xrandr \
        --output DP-1 --primary --mode 2560x1440 --rate 144 --pos 1080x240 --rotate normal
    # --output DP-1 --primary --mode 2560x1440 --rate 144 --pos 1080x240 --rotate normal \
    # --output HDMI-2 --mode 1920x1080 --rate 144 --pos 0x0 --rotate left
end

function start-up --description "Graphical user session start-up script"
    fixmonitors # Fixes monitors
    fix_brave_lock # Removes brave lock file if hostname changed, avoids brave locking down.
    xset r rate 200 35 # keyboard fix
    if test (hostname) = desktop
        xinput set-prop 9 "libinput Accel Speed" -0.60 # mouse fix
    end
end

function s --description "Alias for 'source'"
    source $argv
end

function mute --description "Silence command output"
    $argv &>/dev/null </dev/null
end

function glove80-flash-firmware
    # Labels to search for
    set labels GLV80RHBOOT GLV80LHBOOT
    set dev ''

    # Find the first matching device
    for label in $labels
        if test -e /dev/disk/by-label/$label
            set dev (readlink -f /dev/disk/by-label/$label)
            break
        end
    end

    # Error if not found
    if test -z "$dev"
        echo "Error: Device with label GLV80RHBOOT or GLV80LHBOOT not found." >&2
        return 1
    end

    # Source file path
    set src ~/Temp/layout.uf2
    if not test -f $src
        echo "Error: File $src not found." >&2
        return 1
    end

    # Ensure mount point exists
    if not test -d /mnt
        sudo mkdir /mnt
    end

    # Mount the device
    sudo mount $dev /mnt
    if test $status -ne 0
        echo "Error: Failed to mount $dev to /mnt." >&2
        return 1
    end

    # Move the file
    sudo cp --no-preserve=ownership $src /mnt/ ||
        { echo "Error: Failed to move the file to /mnt." >&2
            sudo umount /mnt
            return 1
        }

    # Unmount the device
    sudo umount /mnt
    if test $status -ne 0
        echo "Error: Failed to unmount /mnt." >&2
        return 1
    end
end

function __claude_sandbox --description "Internal: launch claude-sandbox for a profile (work|personal|...)"
    set -l profile $argv[1]
    set -l path .
    if set -q argv[2]
        set path $argv[2]
    end
    set -l repo (realpath $path)
    # Live state + credentials (never in the repo), one dir per profile.
    set -lx CLAUDE_STATE_DIR "$HOME/.claude-$profile"
    # Versioned config, two-way synced with the dotfiles working copy.
    set -lx CLAUDE_PROFILE_DIR "$HOME/dotfiles/claude/profiles/$profile"
    # Create as our user, else docker makes the bind mount root-owned.
    mkdir -p $CLAUDE_STATE_DIR
    docker compose -f ~/.local/share/claude-sandbox/docker-compose.yml run --rm \
        -v $repo:/claude claude
end

# Mostly used for quick-testing symlinked from home-manager configs
function unsymlink --description "Replace symlink(s) with real copies; safe around symlinked parents, fix ownership/permissions"
    function __unsymlink_parent_symlink --argument-names p
        set -l cur (dirname -- "$p")
        while test "$cur" != / -a "$cur" != "."
            if test -L "$cur"
                echo "$cur"
                return 0
            end
            set cur (dirname -- "$cur")
        end
        return 1
    end

    # Copy helper: copy $src to $dst *without* preserving owner/group.
    function __copy_real --argument-names src dst
        # Prefer rsync if available: best control over owner/group/perm
        if type -q rsync
            if test -d "$src"
                rsync -a --no-owner --no-group --chmod=u+rwX,go-w "$src"/ "$dst"/
            else
                # make parent and copy single file
                mkdir -p (dirname -- "$dst")
                rsync -a --no-owner --no-group --chmod=u+rwX,go-w "$src" "$dst"
            end
        else
            # Fallback to cp: avoid preserving owner/group; then chmod
            if test -d "$src"
                mkdir -p "$dst"
                cp -a --no-preserve=ownership,group "$src"/. "$dst"/
            else
                mkdir -p (dirname -- "$dst")
                cp -a --no-preserve=ownership,group "$src" "$dst"
            end
            chmod -R u+rwX,go-w "$dst"
        end
    end

    function __unsymlink_one --argument-names target
        if test -z "$target"
            echo "Error: no path provided." >&2
            return 1
        end
        if not test -e "$target"
            echo "Error: '$target' does not exist." >&2
            return 1
        end
        if not test -L "$target"
            echo "Error: '$target' is not a symlink." >&2
            return 1
        end

        set -l parent_symlink (__unsymlink_parent_symlink "$target")
        if test -n "$parent_symlink"
            echo "Error: '$target' is inside symlinked dir '$parent_symlink'. Aborting." >&2
            return 1
        end

        set -l resolved (realpath "$target" 2>/dev/null)
        if test -z "$resolved"
            echo "Error: failed to resolve '$target'." >&2
            return 1
        end

        set -l tmp "$target.__unsymlink_tmp.$fish_pid"
        echo "Unsymlinking: $target -> $resolved"

        # Create tmp container matching type
        if test -d "$resolved"
            mkdir -p "$tmp"
        else
            # ensure tmp is a path, not an existing dir
            mkdir -p (dirname -- "$tmp")
        end

        # Copy contents without preserving owner/group; ensure user-writable
        __copy_real "$resolved" "$tmp"
        if test $status -ne 0
            echo "Error: copy failed for '$resolved'." >&2
            rm -rf "$tmp"
            return 1
        end

        # Replace symlink
        rm "$target"
        mv "$tmp" "$target"

        # Final safety: ensure you can write
        if test -d "$target"
            chmod -R u+rwX "$target"
        else
            chmod u+rw "$target"
        end

        echo "Done: replaced '$target' with a real, user-owned copy."
    end

    function __unsymlink_walk_dir --argument-names root
        if not test -d "$root"
            echo "Error: '-r' expects a directory, got '$root'." >&2
            return 1
        end
        set -l parent_symlink (__unsymlink_parent_symlink "$root")
        if test -n "$parent_symlink"
            echo "Error: root '$root' is inside symlinked dir '$parent_symlink'. Aborting." >&2
            return 1
        end

        if test -L "$root"
            __unsymlink_one "$root"
            return $status
        end

        set -l rc 0
        find "$root" -type l -print0 | while read -lz link
            __unsymlink_one "$link"
            if test $status -ne 0
                set rc 1
            end
        end
        return $rc
    end

    # ---- arg parsing / stdin ----
    set -l mode single
    if test (count $argv) -gt 0 -a "$argv[1]" = -r
        set mode recursive
        set -e argv[1]
    end

    set -l path
    if test (count $argv) -gt 0
        set path $argv[1]
    else
        set path (string trim (cat))
    end

    if test -z "$path"
        echo "Usage: unsymlink PATH | unsymlink -r DIR" >&2
        return 1
    end

    if test "$mode" = recursive
        __unsymlink_walk_dir "$path"
    else
        __unsymlink_one "$path"
    end
end

function git-step --description "If on a branch, checkout the first commit; if detached, checkout the next commit along recorded branch"
    # Ensure we're inside a git repo
    if not command git rev-parse --is-inside-work-tree 2>/dev/null
        echo "Not inside a Git repository." >&2
        return 1
    end

    # Refuse if working tree isn't clean
    if not command git diff --quiet; or not command git diff --cached --quiet
        echo "Working tree has uncommitted changes. Commit/stash them first." >&2
        return 1
    end

    # Helper paths & values
    set -l git_dir (git rev-parse --git-dir)
    set -l state_file "$git_dir/step_through_branch"

    # Are we on a branch?
    set -l branch (git symbolic-ref -q --short HEAD)

    if test -n "$branch"
        # On a branch: remember it and jump to its first commit along first-parent history
        echo -n $branch >$state_file

        set -l first_commit (git rev-list --first-parent --reverse $branch | head -n 1)
        if test -z "$first_commit"
            echo "Could not determine the first commit for branch '$branch'." >&2
            return 1
        end

        echo "Stepping on branch '$branch' → first commit $first_commit"
        command git checkout --detach $first_commit
        return $status
    else
        # Detached: figure out which branch to follow
        set -l follow_branch ""
        if test -f $state_file
            set follow_branch (cat $state_file)
        else
            # Fallback: pick a branch that contains current commit (first match)
            set -l containing (git branch --contains HEAD --format="%(refname:short)" | head -n 1)
            if test -n "$containing"
                set follow_branch $containing
                echo -n $follow_branch >$state_file
            end
        end

        if test -z "$follow_branch"
            echo "No recorded branch to step along (and none detected). Start from a branch first." >&2
            return 1
        end

        # Build the first-parent, oldest→newest list for that branch
        set -l commits (git rev-list --first-parent --reverse $follow_branch)
        if test (count $commits) -eq 0
            echo "No commits found on branch '$follow_branch'." >&2
            return 1
        end

        set -l cur (git rev-parse HEAD)

        # Find current commit in the list and take the next one
        set -l idx 0
        for i in (seq 1 (count $commits))
            if test $commits[$i] = $cur
                set idx $i
                break
            end
        end

        if test $idx -eq 0
            echo "Current commit is not on branch '$follow_branch' (first-parent path). Record a different branch by running from that branch." >&2
            return 1
        end

        set -l next_idx (math $idx + 1)
        if test $next_idx -gt (count $commits)
            echo "Already at the tip of '$follow_branch'." >&2
            return 0
        end

        set -l next_commit $commits[$next_idx]
        echo "Stepping along '$follow_branch' → next commit $next_commit ($next_idx / "(count $commits)")"
        command git checkout --detach $next_commit
        return $status
    end
end

function dps --description "Docker ps with custom format"
    docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Command}}\t{{.Ports}}\t{{.Size}}"
end

function srt-mp4 --description "Extract srt from .zip and add subtitles to mp4 file"
    extract-srt $argv[1]; or return $status
    ffmpeg -i output.mp4 -i subtitles.srt -c copy -c:s mov_text output-srt.mp4
end

function to_temp_file --description "Pipe data into temp file and returns it"
    set -f input (string collect)

    set -f file (mktemp)

    echo $input >$file
    echo $file
end

function open_temp --description "Save into temp file and open it"
    set -f input (string collect)

    set -f file (echo $input | to_temp_file)
    if set -q argv[1]
        mv $file $file.$argv[1]
        set -f file $file.$argv[1]
    end
    open $file
end

function trash-empty
    sudo rm -rf ~/.local/share/Trash/files/*
end

function oneko-chase
    oneko -neko -speed 20 &
    oneko -neko -speed 50 -rv &
    oneko -tora -speed 15 &
    oneko -dog -speed 30
    oneko -bsd_daemon -speed 40 &
    oneko -sakura -speed 35 &
    oneko -tomoyo -speed 25 &
end

function lute --description "run lute container"
    mkdir -p ~/.local/share/LuteData
    mkdir -p ~/.local/share/LuteDataBackup
    docker start lute || docker run -d --name lute -p 5001:5001 -v ~/.local/share/LuteData:/lute_data -v ~/.local/share/LuteDataBackup:/lute_backup jzohrab/lute3
end

function klute --description "kill lute"
    docker kill lute
end

function txr --description "text replace"
    rg -l "$argv[1]" | xargs sed -i "s/$argv[1]/$argv[2]/g"
end

function yt --description "Alias for youtube-tui"
    youtube-tui $argv
end

function dc
    docker compose $argv
end

function cut-mp4
    ffmpeg -ss $argv[1] -to $argv[2] -i orig.mp4 -c copy output.mp4
end

function y
    yank | clip
end
