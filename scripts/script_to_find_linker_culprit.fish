#!/usr/bin/env fish

if test (count $argv) -eq 0
    echo "Usage: bisect-ld.fish <command> [args...]"
    exit 1
end

set original_ld $LD_LIBRARY_PATH
set ld_list (string split ":" $LD_LIBRARY_PATH)

echo "Initial LD_LIBRARY_PATH entries:"
for p in $ld_list
    echo "  $p"
end
echo

set last_removed ""

while true
    # Rebuild LD_LIBRARY_PATH from current list
    set -x LD_LIBRARY_PATH (string join ":" $ld_list)

    echo "Trying with" (count $ld_list) "entries..."
    $argv
    set status_code $status

    if test $status_code -eq 0
        echo
        echo "Command succeeded."
        if test -n "$last_removed"
            echo "Culprit path was:"
            echo "  $last_removed"
        else
            echo "It worked even with full LD_LIBRARY_PATH."
        end
        break
    end

    if test (count $ld_list) -eq 0
        echo "Still failing even with empty LD_LIBRARY_PATH."
        break
    end

    # Remove last entry
    set last_removed $ld_list[-1]
    echo "Failed. Removing: $last_removed"
    set -e ld_list[-1]
end

# Restore original
set -x LD_LIBRARY_PATH $original_ld
