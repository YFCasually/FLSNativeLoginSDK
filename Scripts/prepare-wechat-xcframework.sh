#!/bin/bash
set -euo pipefail

if [[ $# -ne 2 || "$2" != *.zip ]]; then
    printf 'Usage: %s <official OpenSDK2.0.5.zip> <new output.zip>\n' "$0" >&2
    exit 2
fi

source_archive=$1
output_archive=$2
if [[ "$output_archive" != /* ]]; then
    output_archive="$PWD/$output_archive"
fi
if [[ -e "$output_archive" || -L "$output_archive" ]]; then
    printf 'Output already exists: %s\n' "$output_archive" >&2
    exit 2
fi

expected_sha=00e7c16d76de05cae3f96fd051b928147a17e2047169a5a6e10631a293f0dd14
actual_sha=$(/usr/bin/shasum -a 256 < "$source_archive")
if [[ "${actual_sha%% *}" != "$expected_sha" ]]; then
    printf 'Input does not match the pinned Tencent OpenSDK 2.0.5 archive.\n' >&2
    exit 1
fi

scratch=$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/fls-wechat.XXXXXX")
trap '/bin/rm -rf "$scratch"' EXIT
/usr/bin/ditto -x -k "$source_archive" "$scratch"
framework="$scratch/WechatOpenSDK.xcframework"

set_platform() {
    local slice=$1 platform=$2
    local plist="$framework/$slice/WechatOpenSDK.framework/Info.plist"
    /usr/libexec/PlistBuddy \
        -c 'Add :CFBundleSupportedPlatforms array' \
        -c "Add :CFBundleSupportedPlatforms:0 string $platform" \
        "$plist"
    /usr/bin/plutil -lint "$plist"
}

set_platform ios-arm64 iPhoneOS
set_platform ios-arm64_x86_64-simulator iPhoneSimulator
/usr/bin/ditto -c -k --keepParent "$framework" "$scratch/result.zip"
# Reserve the new output path without replacing an existing file.
/bin/bash -C -c '/bin/cat "$1" > "$2"' _ "$scratch/result.zip" "$output_archive"
/usr/bin/shasum -a 256 "$output_archive"
