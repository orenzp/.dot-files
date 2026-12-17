# Set the cmux tab title to the current git repo name (or folder name) whenever
# the tab is at a Fish prompt (not inside an active agy/claude session).
# Shares /tmp/cmux-title-$CMUX_SURFACE_ID with the agy/claude statusline scripts
# so exiting an AI session automatically restores the repo title.
if status is-interactive; and set -q CMUX_SURFACE_ID
    function __cmux_repo_title --on-event fish_prompt
        set -l title ""
        set -l git_root (git rev-parse --show-toplevel 2>/dev/null)
        if test -n "$git_root"
            set title (path basename "$git_root")
        else if test "$PWD" = "$HOME"
            set title "~"
        else
            set title (path basename "$PWD")
        end

        set -l cache_file "/tmp/cmux-title-$CMUX_SURFACE_ID"
        if test -f "$cache_file"; and test (cat "$cache_file" 2>/dev/null) = "$title"
            return
        end
        printf '%s' "$title" > "$cache_file"

        set -l cmux_bin ""
        if set -q CMUX_BUNDLED_CLI_PATH; and test -x "$CMUX_BUNDLED_CLI_PATH"
            set cmux_bin "$CMUX_BUNDLED_CLI_PATH"
        else if test -x /Applications/cmux.app/Contents/Resources/bin/cmux
            set cmux_bin /Applications/cmux.app/Contents/Resources/bin/cmux
        else if type -q cmux
            set cmux_bin (command -v cmux)
        else
            return
        end

        "$cmux_bin" rename-tab --surface "$CMUX_SURFACE_ID" "$title" >/dev/null 2>&1 &
        disown 2>/dev/null
    end
end
