function extract-srt --description "Extract only .srt file from zip"
    if not command -q unzip
        echo "Error: 'unzip' command not found. Please install it first."
        return 1
    end

    if not command -q iconv
        echo "Error: 'iconv' command not found. Please install it first."
        return 1
    end

    if test (count $argv) -ne 1
        echo "Usage: extract_subtitles <archive.zip>"
        return 1
    end

    set zipfile $argv[1]

    if not test -f $zipfile
        echo "Error: File '$zipfile' not found."
        return 1
    end

    # Create a temporary directory for extraction
    set tmpdir (mktemp -d)

    # Extract only .srt files into the temp directory
    unzip -j "$zipfile" '*.srt' -d "$tmpdir" >/dev/null 2>&1

    # Check if extraction succeeded
    set srtfile (find "$tmpdir" -type f -name '*.srt' | head -n 1)
    if test -z "$srtfile"
        echo "No .srt files found in archive."
        rm -rf "$tmpdir"
        return 1
    end

    # Rename the .srt file
    mv "$srtfile" (dirname "$zipfile")/subtitles.srt

    # Clean up
    rm -rf "$tmpdir"
    rm "$zipfile"

    # Convert file to utf-8
    iconv -f CP1250 -t UTF-8 subtitles.srt -o subtitles.srt

    echo "Extracted subtitles to '(dirname "$zipfile")/subtitles.srt' and deleted '$zipfile'."
end
