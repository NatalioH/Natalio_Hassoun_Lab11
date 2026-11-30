#!/usr/bin/env bash
set -euo pipefail

screenshots=dist
status_dir="$(mktemp -d)"
trap 'rm -rf -- "$status_dir"' EXIT

capture() {
    local name=$1 title=$2 status_file window terminal_pid
    shift 2
    status_file="$status_dir/$name"
    xterm -hold -T "$title" -fa 'DejaVu Sans Mono' -fs 14 -geometry 112x22+0+0 \
        -bg '#17212b' -fg '#edf2f7' -cr '#edf2f7' -b 16 \
        -e bash -ec 'status_file=$1; shift; trap "echo \$? > \"$status_file\"" EXIT; "$@"' \
        _ "$status_file" "$@" >"$status_file.log" 2>&1 &
    terminal_pid=$!

    for ((attempt = 0; attempt < 300; attempt++)); do
        if [[ -s "$status_file" ]] || ! kill -0 "$terminal_pid" 2>/dev/null; then
            break
        fi
        sleep 0.2
    done

    if [[ ! -s "$status_file" || "$(< "$status_file")" != 0 ]]; then
        kill "$terminal_pid" 2>/dev/null || true
        printf 'Terminal command failed for %s\n' "$name" >&2
        cat "$status_file.log" >&2
        return 1
    fi

    window="$(xdotool search --onlyvisible --name "^$title$" | head -n 1)"
    sleep 1
    import -window "$window" "$screenshots/$name.png"
    kill "$terminal_pid"
    wait "$terminal_pid" 2>/dev/null || true
}

capture debian-build 'Lab 11 Debian build' bash -ec '
    . /etc/os-release
    printf "%s (%s)\n\n" "$PRETTY_NAME" "$(dpkg --print-architecture)"
    printf "$ %s\n" "bash scripts/build-deb.sh"
    bash scripts/build-deb.sh
    printf "\n$ %s\n" "ls -lh dist/helloworld_Natalio_Hassoun.deb"
    ls -lh dist/helloworld_Natalio_Hassoun.deb
'

dpkg --remove helloworld

capture debian-install-and-run 'Lab 11 Debian installation' bash -ec '
    . /etc/os-release
    printf "%s (%s)\n\n" "$PRETTY_NAME" "$(dpkg --print-architecture)"
    printf "$ %s\n" "dpkg -i dist/helloworld_Natalio_Hassoun.deb"
    dpkg -i dist/helloworld_Natalio_Hassoun.deb
    printf "\n$ %s\n" "dpkg -l helloworld"
    DPKG_PAGER=cat PAGER=cat dpkg -l helloworld
    printf "\n$ helloworld\n"
    greeting="$(helloworld)"
    printf "%s\n" "$greeting"
    test "$greeting" = "Hello, World from Natalio_Hassoun!"
'
