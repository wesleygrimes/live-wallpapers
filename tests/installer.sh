#!/bin/bash
# Run locally on macOS. The installer uses the checked-in HEICs and a fake display.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/live-wallpapers-test.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
export HOME="$tmp/home with spaces" NO_COLOR=1
export root
file="$HOME/Pictures/Live Wallpapers/Blue Ridge Workshop"

# Keep these substitutions in the test copy only. Refuse to call a real setter.
sed -e 's|/usr/bin/curl |./fetch |' -e 's|/usr/bin/osascript |./display |' "$root/install.sh" > install.sh
if grep -qE '(/usr/bin/|[[:space:]])(curl|osascript) -' install.sh; then
    echo 'The installer still invokes live commands.' >&2
    exit 1
fi
cat > fetch <<'MOCK'
#!/bin/sh
set -eu
while [ "$1" != --output ]; do shift; done
dest=$2
path=${3#https://raw.githubusercontent.com/wesleygrimes/live-wallpapers/}
printf '%s\n' "$path" >> requests
case "${simulate:-ok}" in
    offline) exit 22 ;;
    corrupt) echo 'truncated' > "$dest" ;;
    ok) cp "$root/${path#*/}" "$dest" ;;
esac
MOCK
cat > display <<'MOCK'
#!/bin/sh
set -eu
test -f "$4"
printf '%s %s\n' "$5" "$4" > applied
MOCK
chmod +x fetch display

reject() {
    if /bin/sh install.sh "$@" > log 2>&1; then
        echo "Unexpected success: $*" >&2
        exit 1
    fi
}

check_install() {
    local variant=$1 mode=$2
    shift 2
    : > applied
    /bin/sh -s "$@" < install.sh > log
    grep -Fq "Workshop - $variant.heic" log
    if [ "$mode" = download ]; then
        test ! -s applied
    else
        grep -Fxq "$mode $file - $variant.heic" applied
    fi
}

/bin/sh install.sh help | grep -q blue-ridge-workshop
reject clock solar
reject --download-only all
reject download --all-displays
reject unknown
test ! -e "$HOME/Pictures"
simulate=offline reject download
simulate=corrupt reject download
test -z "$(ls -A "$HOME/Pictures/Live Wallpapers")"
echo 'personal file' > "$file - Solar.heic"
reject download
grep -qx 'personal file' "$file - Solar.heic"
mv "$file - Solar.heic" original
ln -s "$tmp/original" "$file - Solar.heic"
reject download
unlink "$file - Solar.heic"
: > requests

check_install Solar download download
check_install Clock download clock download
check_install Solar all all
check_install Solar primary solar
check_install Clock primary clock
check_install Clock all blue-ridge-workshop clock all
check_install Clock all -- --all-displays --clock
check_install Solar download -- --download-only
test "$(wc -l < requests)" -eq 2
echo 'Downloads, integrity checks, file conflicts, shortcuts and cache passed.'

# Exercise the actual pipe and a separate controlling terminal.
expect <<'EXPECT'
set timeout 5
log_user 0
proc start {file} {
    global spawn_id
    spawn -noecho /bin/sh -c "cat $file | /bin/sh"
    expect_after {
        timeout {puts stderr "Timed out waiting for a prompt"; exit 1}
        eof {puts stderr "Installer quit unexpectedly"; exit 1}
    }
}
proc finish {} {
    global spawn_id
    expect eof
    if {[lindex [wait] 3] != 0} {exit 1}
}
start install.sh
expect -exact {Schedule [1]}
send "q\r"
expect -exact "Cancelled"
finish
start install.sh
expect -exact {Schedule [1]}
send "1\r"
expect -exact {Install [1]}
send "q\r"
expect -exact "Cancelled"
finish
start install.sh
expect -exact {Schedule [1]}
send "9\r"
expect -exact "Choose 1 or 2"
send "2\r"
expect -exact {Install [1]}
send "3\r"
expect -exact "Workshop - Clock.heic"
expect -exact "unchanged"
finish
start install.sh
expect -exact {Schedule [1]}
send "\r"
expect -exact {Install [1]}
send "2\r"
expect -exact "Workshop - Solar.heic"
finish
EXPECT
grep -Fxq "all $file - Solar.heic" applied
echo 'Guided installation, cancellation, invalid input and default choices passed.'
