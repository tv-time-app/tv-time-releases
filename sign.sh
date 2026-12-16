#!/usr/bin/env bash
# Sign a reviewed three-platform candidate. Never put the signing key in a checkout.
set -euo pipefail
tag=${1:?version like v0.4.0}
revision=${2:?full app SHA}
dir=${3:?archive directory}
key=${TV_TIME_SIGNING_KEY:-"$HOME/.config/tv-time/update-ed25519.pem"}
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ && $revision =~ ^[a-f0-9]{40}$ ]]
here=$(cd "$(dirname "$0")" && pwd)
app="$here/../app"
builder=$(sed -n 's/^ *builder_revision: //p' "$here/.github/workflows/preview.yml")
[[ $builder =~ ^[a-f0-9]{40}$ ]]
[[ "v$(git -C "$app" show "$revision:Cargo.toml" | awk -F'"' '/^version = "/ { print $2; exit }')" == "$tag" ]]
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
openssl pkey -in "$key" -pubout -outform DER -out "$tmp/key.der"
tail -c 32 "$tmp/key.der" > "$tmp/pub"
git -C "$app" show "$revision:assets/update-ed25519.pub" | cmp - "$tmp/pub"
openssl pkey -in "$key" -pubout -out "$tmp/pub.pem"
cd "$dir"
files=(tv-time-linux-x86_64.tar.gz tv-time-macos-arm64.zip tv-time-windows-x86_64.zip)
for name in "${files[@]}"; do
    [[ -f $name && ! -L $name ]]
    case "$name" in
        *.zip) unzip -tq "$name" >/dev/null; unzip -p "$name" SOURCE > "$tmp/source" ;;
        *) tar -xOzf "$name" ./SOURCE > "$tmp/source" ;;
    esac
    [[ $(sed -n 1p "$tmp/source" | tr -d '\r') == "$revision" ]]
    [[ $(sed -n 2p "$tmp/source" | tr -d '\r') == "$builder" ]]
done
shasum -a 256 "${files[@]}" > SHA256SUMS
while read -r hash name; do
    printf '%s %s %s' "$tag" "$name" "$hash" > "$tmp/message"
    openssl pkeyutl -sign -rawin -inkey "$key" -in "$tmp/message" -out "$tmp/$name.sig"
    openssl pkeyutl -verify -rawin -pubin -inkey "$tmp/pub.pem" -sigfile "$tmp/$name.sig" -in "$tmp/message"
    cp "$tmp/$name.sig" "$name.sig"
done < SHA256SUMS
