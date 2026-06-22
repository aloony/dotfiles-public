# runs on changes to development shell variable, when entering or exiting it
function __development_shell --on-variable IN_NIX_SHELL
    if set -q IN_NIX_SHELL[1]
        # source local config if exists
        if test -f ./config.fish
            source ./config.fish
        end
    else
        # deactivate python venv if any
        if type -q deactivate
            deactivate
        end
    end
end
