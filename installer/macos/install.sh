#!/bin/sh
set -eu

# FrameFlow's macOS standalone installer. A normal install owns ~/Applications; --upgrade replaces only the FrameFlow bundle
# the running app identified, so an app dragged to /Applications can update after the administrator approves macOS's prompt.

source_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
default_install_dir="$HOME/Applications/FrameFlow.app"
install_dir=$default_install_dir
upgrade=false

case "${1:-}" in
    '')
        ;;
    --upgrade)
        upgrade=true
        if [ "$#" -gt 2 ]; then
            printf '%s\n' 'Usage: install.sh [--upgrade [FrameFlow.app path]]' >&2
            exit 1
        fi
        if [ "$#" -eq 2 ]; then
            install_dir=$2
        fi
        ;;
    --help|-h)
        printf '%s\n' 'Usage: install.sh [--upgrade [FrameFlow.app path]]'
        exit 0
        ;;
    *)
        printf '%s\n' 'Usage: install.sh [--upgrade [FrameFlow.app path]]' >&2
        exit 1
        ;;
esac

bundle_id() {
    /usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$1/Contents/Info.plist" 2>/dev/null || true
}

is_frameflow_bundle() {
    [ -d "$1" ] && [ ! -L "$1" ] && [ -x "$1/Contents/MacOS/FrameFlow" ] && [ "$(bundle_id "$1")" = 'com.frameflow.app' ]
}

has_valid_signature() {
    /usr/bin/codesign --verify --deep --strict "$1" >/dev/null 2>&1
}

if ! is_frameflow_bundle "$source_dir/FrameFlow.app"; then
    printf '%s\n' "Payload validation failed: $source_dir/FrameFlow.app is not a FrameFlow application bundle." >&2
    exit 1
fi

if [ "$upgrade" = true ]; then
    # Do not let a downloaded archive replace an arbitrary app: FrameFlow only supports its two documented locations.
    if [ "$install_dir" != "$HOME/Applications/FrameFlow.app" ] && [ "$install_dir" != '/Applications/FrameFlow.app' ]; then
        printf '%s\n' "Cannot upgrade an app outside the supported Applications folders: $install_dir" >&2
        exit 1
    fi
    if ! is_frameflow_bundle "$install_dir"; then
        printf '%s\n' "No existing FrameFlow application bundle was found at $install_dir." >&2
        exit 1
    fi

    parent_dir=$(dirname -- "$install_dir")
    # /Applications is normally root-owned. The privileged shell first copies the payload into a root-owned workspace,
    # verifies both bundles there, and performs the swap itself. No payload script runs with administrator privileges.
    if [ ! -w "$parent_dir" ] || [ ! -O "$install_dir" ]; then
        exec /usr/bin/osascript - "$source_dir" "$install_dir" <<'APPLESCRIPT'
on run argv
  set rootCommand to "set -eu; work_dir=$(/usr/bin/mktemp -d /private/tmp/frameflow-update.XXXXXX); cleanup() { /bin/rm -rf -- \"$work_dir\"; }; trap cleanup EXIT HUP INT TERM; /usr/bin/ditto \"$1\" \"$work_dir/payload\"; source_app=\"$work_dir/payload/FrameFlow.app\"; staged_app=\"$work_dir/staged.app\"; previous_app=\"$work_dir/previous.app\"; source_id=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' \"$source_app/Contents/Info.plist\" 2>/dev/null || true); target_id=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' \"$2/Contents/Info.plist\" 2>/dev/null || true); [ -d \"$source_app\" ] && [ ! -L \"$source_app\" ] && [ -x \"$source_app/Contents/MacOS/FrameFlow\" ] && [ \"$source_id\" = com.frameflow.app ] && [ -d \"$2\" ] && [ ! -L \"$2\" ] && [ -x \"$2/Contents/MacOS/FrameFlow\" ] && [ \"$target_id\" = com.frameflow.app ] && /usr/bin/codesign --verify --deep --strict \"$source_app\" || exit 1; owner=$(/usr/bin/stat -f '%u:%g' \"$2\"); /usr/bin/ditto \"$source_app\" \"$staged_app\"; /usr/sbin/chown -R \"$owner\" \"$staged_app\"; /usr/bin/codesign --verify --deep --strict \"$staged_app\"; /bin/mv \"$2\" \"$previous_app\"; if ! /bin/mv \"$staged_app\" \"$2\"; then if ! /bin/mv \"$previous_app\" \"$2\"; then trap - EXIT HUP INT TERM; printf '%s\n' \"Could not activate the update or restore the previous FrameFlow app. Your previous app remains at $previous_app\" >&2; exit 1; fi; exit 1; fi; /usr/bin/xattr -dr com.apple.quarantine \"$2\" 2>/dev/null || true; printf '%s\n' \"Updated $2\""
  do shell script "/bin/sh -c " & quoted form of rootCommand & " frameflow-root-update " & (quoted form of item 1 of argv) & " " & (quoted form of item 2 of argv) with administrator privileges
end run
APPLESCRIPT
    fi

    work_dir=$(mktemp -d "$parent_dir/.frameflow-update.XXXXXX")
    staged_app="$work_dir/FrameFlow.app"
    previous_app="$work_dir/previous.app"
    cleanup() { rm -rf -- "$work_dir"; }
    trap cleanup EXIT HUP INT TERM

    /usr/bin/ditto "$source_dir/FrameFlow.app" "$staged_app"
    if ! is_frameflow_bundle "$staged_app"; then
        printf '%s\n' 'Staged payload validation failed.' >&2
        exit 1
    fi
    if ! has_valid_signature "$staged_app"; then
        printf '%s\n' 'Staged payload signature verification failed; the existing FrameFlow app was not changed.' >&2
        exit 1
    fi
    if ! mv "$install_dir" "$previous_app"; then
        printf '%s\n' "Could not prepare $install_dir for the update." >&2
        exit 1
    fi
    if ! mv "$staged_app" "$install_dir"; then
        if ! mv "$previous_app" "$install_dir"; then
            trap - EXIT HUP INT TERM
            printf '%s\n' "Could not activate the update or restore the previous FrameFlow app. Your previous app remains at $previous_app" >&2
            exit 1
        fi
        printf '%s\n' "Could not activate the update; the previous FrameFlow app was restored." >&2
        exit 1
    fi
    /usr/bin/xattr -dr com.apple.quarantine "$install_dir" 2>/dev/null || true
    trap - EXIT HUP INT TERM
    cleanup
    printf '%s\n' "Updated $install_dir"
    exit 0
fi

bin_dir="$HOME/.local/bin"
if [ -e "$install_dir" ] || [ -L "$install_dir" ]; then
    printf '%s\n' "An installation already exists at $install_dir. Run uninstall.sh first."
    exit 1
fi
# A frameflow link left by an earlier FrameFlow whose app is gone (moved to the Trash instead of uninstall.sh) is replaced.
# Anything else at that path isn't ours and stays.
stale_link=false
if [ -L "$bin_dir/frameflow" ] && [ ! -e "$bin_dir/frameflow" ]; then
    case $(readlink "$bin_dir/frameflow") in
        */FrameFlow.app/Contents/MacOS/frameflow-cli) stale_link=true ;;
    esac
fi
if [ "$stale_link" = false ] && { [ -e "$bin_dir/frameflow" ] || [ -L "$bin_dir/frameflow" ]; }; then
    printf '%s\n' "$bin_dir/frameflow already exists. Remove or rename it before installing FrameFlow."
    exit 1
fi
mkdir -p "$HOME/Applications" "$bin_dir"
/usr/bin/ditto "$source_dir/FrameFlow.app" "$install_dir"
# ditto keeps the download's quarantine flag: macOS would then start FrameFlow from a translocated copy and could stop
# the frameflow command without a word (#316).
/usr/bin/xattr -dr com.apple.quarantine "$install_dir" 2>/dev/null || true
if [ "$stale_link" = true ]; then
    rm -f -- "$bin_dir/frameflow"
    printf '%s\n' "Replaced the frameflow link left by an earlier installation."
fi
ln -s "$install_dir/Contents/MacOS/frameflow-cli" "$bin_dir/frameflow"
printf '%s\n' "Installed $install_dir" "CLI: $bin_dir/frameflow (add $bin_dir to PATH if needed)."
printf '%s\n' 'Open FrameFlow from Applications. Grant Accessibility and Finder Automation access when requested.'
printf '%s\n' 'If FrameFlow is already listed and switched on under Accessibility, remove it with the - button and add it again with +.'
