#!/usr/bin/env bash
set -euo pipefail

project="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ "$(dpkg --print-architecture)" != amd64 ]]; then
    printf 'Build this package on amd64 Debian or Ubuntu.\n' >&2
    exit 1
fi

# Staging in /tmp preserves Linux ownership and permissions on WSL.
staging="$(mktemp -d)"
trap 'rm -rf -- "$staging"' EXIT
chmod 0755 "$staging"
mkdir -p "$staging/DEBIAN" "$staging/usr/local/bin" "$staging/usr/share/doc/helloworld"
mkdir -p "$project/dist"

gcc -std=c11 -O2 -Wall -Wextra -Werror -o "$staging/usr/local/bin/helloworld" "$project/src/helloworld.c"
install -m 0644 "$project/packaging/debian/control" "$staging/DEBIAN/control"
install -m 0644 "$project/README.md" "$project/user_guide.txt" "$staging/usr/share/doc/helloworld/"

package="$project/dist/helloworld_Natalio_Hassoun.deb"
printf '+ dpkg-deb --root-owner-group --build %q %q\n' "$staging" "$package"
dpkg-deb --root-owner-group --build "$staging" "$package"
