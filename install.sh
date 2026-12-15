#!/bin/sh
set -eu

# Each entry pins the scene ID, title, artwork commit, and Solar and Clock SHA-256s.
# Keep the catalog here so a piped installation needs only this script and one HEIC.
catalog() {
    printf '%s|%s|%s|%s|%s\n' \
        blue-ridge-workshop 'Blue Ridge Workshop' \
        743617d5e371c68916d3dbeb896fb4e473721575 \
        5f062fbbfd76aa3da55553b496a5077887acc8f5ed4bdb999f16e142f90d0318 \
        c2c4cd7e4151e0d473a776964d14ff96bb4d7a882bdd65b2926cfcc8b1c84895
}

usage() {
    cat <<'HELP'
Usage: sh install.sh [scene] [solar | clock] [primary | all | download]

Run without arguments for the guided installer. An explicit option skips
the prompts. The defaults are the first scene, Solar, and the main display.

  solar      Follow the sun at your location.
  clock      Follow fixed local times.
  primary    Set the main display.
  all        Set every connected display.
  download   Save the HEIC without changing the desktop.
  help       Show this help.

Piping from curl? Use "sh -s all" or "sh -s clock download".

Available scenes
HELP
    catalog | while IFS='|' read -r id title _rest; do
        printf '  %s  (%s)\n' "$title" "$id"
    done
}

fail() {
    printf 'Live Wallpapers: %s\n' "$*" >&2
    exit 1
}

colors() {
    bold='' accent='' muted='' green='' reset=''
    if [ -t 1 ] && [ "${TERM:-dumb}" != dumb ] && [ -z "${NO_COLOR:-}" ]; then
        bold=$(printf '\033[1m')
        accent=$(printf '\033[38;5;215m')
        muted=$(printf '\033[38;5;109m')
        green=$(printf '\033[38;5;150m')
        reset=$(printf '\033[0m')
    fi
}

option() {
    printf '  %s%s%s   %-18s%s%s%s\n' "$accent" "$1" "$reset" "$2" "$muted" "$3" "$reset"
}

ask() {
    # stdin holds the rest of the installer when the user runs curl | sh.
    printf '  %s%s%s [1] %s›%s ' "$bold" "$1" "$reset" "$accent" "$reset"
    if ! read -r answer <&3; then
        printf '\n'
        exit 1
    fi
    case "$answer" in
        '') answer=1 ;;
        q|Q|quit) printf '  Cancelled.\n'; exit 0 ;;
    esac
}

select_scene() {
    i=0
    while IFS='|' read -r id title revision solar_hash clock_hash; do
        i=$((i + 1))
        if [ "$1" = "$id" ] || [ "$1" = "$i" ]; then
            return 0
        fi
    done <<SCENES
$(catalog)
SCENES
    return 1
}

guide() {
    if ! ( : </dev/tty ) 2>/dev/null; then
        fail 'No terminal available. Use sh -s download to save a wallpaper or sh -s solar to apply it.'
    fi
    exec 3</dev/tty
    printf '\n  %s%sLive Wallpapers%s    %smacOS  /  q to quit%s\n' "$bold" "$accent" "$reset" "$muted" "$reset"
    if select_scene 2; then
        printf '\n'
        n=0
        while IFS='|' read -r _key label _rest; do
            n=$((n + 1))
            option "$n" "$label" ''
        done <<SCENES
$(catalog)
SCENES
        ask 'Wallpaper'
        until select_scene "$answer"; do
            printf '  Choose a wallpaper from the list.\n'
            ask 'Wallpaper'
        done
    else
        select_scene 1 || fail 'The catalog is empty.'
    fi

    printf '\n  %s%s%s\n\n' "$bold" "$title" "$reset"
    option 1 'Solar' 'Local sunrise and sunset'
    option 2 'Clock' 'Lamplight from 8 PM to 5 AM'
    while :; do
        ask 'Schedule'
        case "$answer" in
            1|solar|Solar) schedule=solar; break ;;
            2|clock|Clock) schedule=clock; break ;;
            *) printf '  Choose 1 or 2.\n' ;;
        esac
    done

    printf '\n'
    option 1 'Main display' 'Set this desktop'
    option 2 'All displays' 'Set every connected display'
    option 3 'Download only' 'Keep my current wallpaper'
    while :; do
        ask 'Install'
        case "$answer" in
            1|primary) mode=primary; break ;;
            2|all) mode=all; break ;;
            3|download) mode=download; break ;;
            *) printf '  Choose 1, 2 or 3.\n' ;;
        esac
    done
    exec 3<&-
    printf '\n'
}

parse_args() {
    schedule='' mode='' scene=''
    for arg in "$@"; do
        case "$arg" in
            help|-h|--help) usage; exit 0 ;;
            solar|clock|--clock)
                value=${arg#--}
                [ "${schedule:-$value}" = "$value" ] || fail 'Choose either solar or clock.'
                schedule=$value ;;
            primary|all|download|--all-displays|--download-only)
                value=${arg#--}
                value=${value%%-*}
                [ "${mode:-$value}" = "$value" ] || fail 'Choose one display option.'
                mode=$value ;;
            *)
                [ -z "$scene" ] || fail 'Choose one wallpaper.'
                scene=$arg ;;
        esac
    done
    select_scene "${scene:-1}" || fail "Unknown wallpaper or option '$scene'. Use sh -s help for choices."
    schedule=${schedule:-solar}
    mode=${mode:-primary}
}

verify() {
    digest=$(/usr/bin/shasum -a 256 < "$1") || return 1
    [ "${digest%% *}" = "$expected" ]
}

save_wallpaper() {
    case "$schedule" in
        solar) expected=$solar_hash; variant=Solar ;;
        clock) expected=$clock_hash; variant=Clock ;;
    esac
    relative="Pictures/Live Wallpapers/$title - $variant.heic"
    file="$HOME/$relative"
    dir=${file%/*}
    mkdir -p "$dir"

    if [ -e "$file" ] || [ -L "$file" ]; then
        if [ ! -f "$file" ] || [ -L "$file" ] || ! verify "$file"; then
            fail "A different file exists at $file. Move it aside and try again."
        fi
        printf '  %s✓%s  Verified existing wallpaper\n' "$green" "$reset"
    else
        printf '  %s↓%s  Downloading %s · %s\n' "$accent" "$reset" "$title" "$variant"
        url="https://raw.githubusercontent.com/wesleygrimes/live-wallpapers/$revision/$id/macos/$id-$schedule.heic"
        tmp=$(mktemp "$dir/.live-wallpapers.XXXXXXXX")
        trap 'rm -f "$tmp"' EXIT
        trap 'exit 1' HUP INT TERM
        /usr/bin/curl -q -fsSL --proto '=https' --retry 2 --connect-timeout 15 --max-time 300 \
            --output "$tmp" "$url" || fail 'Download failed. Try again later.'
        verify "$tmp" || fail 'The download failed its SHA-256 check. Nothing was installed.'
        mv -n "$tmp" "$file"
        [ ! -e "$tmp" ] || fail "Another file appeared at $file. Please try again."
        trap - EXIT HUP INT TERM
        printf '  %s✓%s  SHA-256 verified\n' "$green" "$reset"
    fi
    printf '  %s✓%s  ~/%s\n' "$green" "$reset" "$relative"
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
    colors
    if [ "$#" -gt 0 ]; then parse_args "$@"; fi
    [ "$(/usr/bin/uname -s)" = Darwin ] || fail 'The installer currently supports macOS.'
    [ "$(/usr/bin/id -u)" != 0 ] || fail 'Run as your own user without sudo.'
    [ -n "${HOME:-}" ] || fail 'Cannot find your home directory.'
    if [ "$#" -eq 0 ]; then guide; fi
    save_wallpaper
    if [ "$mode" = download ]; then
        printf '\n  Saved. Your current wallpaper is unchanged.\n\n'
    else
        apply_wallpaper || fail "To finish manually, drag $file into System Settings → Wallpaper."
        printf '\n  %s%s%s · %s is set.\n' "$bold" "$title" "$reset" "$variant"
        printf '  If the scene stays still, choose Dynamic in Wallpaper settings.\n\n'
    fi
}

# Read the full script before the first prompt, download or desktop change.
main "$@"
