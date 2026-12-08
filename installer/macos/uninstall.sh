#!/bin/sh
set -eu

install_dir="$HOME/Applications/FrameFlow.app"
if [ -L "$install_dir" ] || [ ! -d "$install_dir" ]; then
    printf '%s\n' "No ordinary FrameFlow app bundle was found at $install_dir."
    exit 1
fi
resolved_parent=$(CDPATH= cd -- "$HOME/Applications" && pwd -P)
resolved_app=$(CDPATH= cd -- "$install_dir" && pwd -P)
if [ "$resolved_app" != "$resolved_parent/FrameFlow.app" ]; then
    printf '%s\n' 'Refusing to remove an app outside the expected Applications directory.'
    exit 1
fi
bundle_id=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$install_dir/Contents/Info.plist")
if [ "$bundle_id" != 'com.frameflow.app' ]; then
    printf '%s\n' 'The bundle is not FrameFlow.'
    exit 1
fi
"$install_dir/Contents/MacOS/FrameFlow" --uninstall-cleanup
if [ -L "$HOME/.local/bin/frameflow" ] && [ "$(readlink "$HOME/.local/bin/frameflow")" = "$install_dir/Contents/MacOS/frameflow-cli" ]; then
    rm -- "$HOME/.local/bin/frameflow"
fi
rm -rf -- "$install_dir"
printf '%s\n' 'FrameFlow was removed. Your settings and conversion results were kept.'
