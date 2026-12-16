#!/usr/bin/env bash
# Run only on the three reviewed packages for an existing TV Time release.
set -euo pipefail
tag=${1:?release tag}
dir=${2:?installer folder}
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
version=${tag#v}
key=${TV_TIME_SIGNING_KEY:-"$HOME/.config/tv-time/update-ed25519.pem"}
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
openssl pkey -in "$key" -pubout -outform DER -out "$tmp/key.der"
tail -c 32 "$tmp/key.der" > "$tmp/pub"
git -C "$here/../app" show "$tag:assets/update-ed25519.pub" | cmp - "$tmp/pub"
openssl pkey -in "$key" -pubout -out "$tmp/pub.pem"
cd "$dir"
files=("TV-Time-$version-macOS-arm64.dmg" "TV-Time-$version-Windows-x64-Setup.exe" "TV-Time-$version-Linux-x86_64.AppImage")
for f in "${files[@]}"; do
    [[ -s "$f" && ! -L "$f" ]]
done
shasum -a 256 "${files[@]}" > INSTALLER-SHA256SUMS
while read -r hash name; do
    printf '%s %s %s' "$tag" "$name" "$hash" > "$tmp/message"
    openssl pkeyutl -sign -rawin -inkey "$key" -in "$tmp/message" -out "$tmp/$name.sig"
    openssl pkeyutl -verify -rawin -pubin -inkey "$tmp/pub.pem" -sigfile "$tmp/$name.sig" -in "$tmp/message"
    cp "$tmp/$name.sig" "$name.sig"
done < INSTALLER-SHA256SUMS
