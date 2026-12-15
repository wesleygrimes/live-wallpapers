#!/bin/sh
set -eu

usage() {
    cat <<'HELP'
Usage: sh install.sh [--clock] [--all-displays | --download-only]

By default, install Workshop Solar and set it on the primary display.
  --clock          Use the fixed local-time schedule.
  --all-displays   Apply to every connected display.
  --download-only  Save the verified HEIC without changing the desktop.
  -h, --help       Show this help.
HELP
}

fail() {
    printf 'Workshop: %s\n' "$*" >&2
    exit 1
}

verify() {
    digest=$(/usr/bin/shasum -a 256 < "$1") || return 1
    [ "${digest%% *}" = "$expected" ]
}

apply_wallpaper() {
    /usr/bin/osascript -l JavaScript - "$file" "$mode" <<'JXA'
ObjC.import('AppKit')

function run(args) {
    const workspace = $.NSWorkspace.sharedWorkspace
    const screens = $.NSScreen.screens
    if (!screens.count) throw new Error('No display is available')

    const url = $.NSURL.fileURLWithPath(args[0])
    const options = $.NSDictionary.dictionaryWithObjectForKey(
        $(true), $.NSWorkspaceDesktopImageAllowClippingKey
    )
    const count = args[1] === 'all' ? screens.count : 1
    for (let i = 0; i < count; i++) {
        const error = Ref()
        const screen = screens.objectAtIndex(i)
        if (!workspace.setDesktopImageURLForScreenOptionsError(url, screen, options, error)) {
            throw new Error(error[0] ? ObjC.unwrap(error[0].localizedDescription) : 'macOS declined the wallpaper')
        }
    }
}
JXA
}

main() {
    variant=Solar
    mode=primary
    for arg in "$@"; do
        case "$arg" in
            --clock) variant=Clock ;;
            --all-displays) [ "$mode" != download ] || fail 'Choose one display mode.'; mode=all ;;
            --download-only) [ "$mode" != all ] || fail 'Choose one display mode.'; mode=download ;;
            -h|--help) usage; exit 0 ;;
            *) usage >&2; fail "Unknown option $arg" ;;
        esac
    done

    [ "$(/usr/bin/uname -s)" = Darwin ] || fail 'This installer requires macOS.'
    [ "$(/usr/bin/id -u)" != 0 ] || fail 'Run as your own user without sudo.'
    [ -n "${HOME:-}" ] || fail 'Cannot find your home directory.'

    revision=1aa613c70739611d0f002e3baac7e2b7d2b55f80
    base="https://raw.githubusercontent.com/wesleygrimes/workshop-dynamic-wallpaper/$revision/wallpapers"
    case "$variant" in
        Solar) expected=5f062fbbfd76aa3da55553b496a5077887acc8f5ed4bdb999f16e142f90d0318 ;;
        Clock) expected=c2c4cd7e4151e0d473a776964d14ff96bb4d7a882bdd65b2926cfcc8b1c84895 ;;
    esac

    dir="$HOME/Pictures/Workshop"
    name="Workshop-$variant.heic"
    file="$dir/$name"
    mkdir -p "$dir"
    if [ -e "$file" ] || [ -L "$file" ]; then
        if [ ! -f "$file" ] || [ -L "$file" ] || ! verify "$file"; then
            fail "A different file exists at $file. Move it aside and try again."
        fi
        printf 'Verified existing wallpaper at %s\n' "$file"
    else
        printf 'Downloading Workshop %s (34 MB)…\n' "$variant"
        tmp=$(mktemp "$dir/.workshop.XXXXXXXX")
        trap 'rm -f "$tmp"' EXIT
        trap 'exit 1' HUP INT TERM
        /usr/bin/curl -q -fsSL --proto '=https' --retry 2 --connect-timeout 15 --max-time 300 \
            --output "$tmp" "$base/$name" || fail 'Download failed. Try again later.'
        verify "$tmp" || fail 'The download failed its SHA-256 check. Nothing was installed.'
        mv -n "$tmp" "$file"
        [ ! -e "$tmp" ] || fail "Another file appeared at $file. Please try again."
        trap - EXIT HUP INT TERM
        printf 'Saved %s\n' "$file"
    fi

    if [ "$mode" != download ]; then
        apply_wallpaper || fail "To finish manually, drag $file into System Settings → Wallpaper."
        printf 'Workshop %s is set. To switch from a still, select Dynamic in System Settings → Wallpaper.\n' "$variant"
    fi
}

# Keep the invocation last so a truncated download cannot start the installation.
main "$@"
