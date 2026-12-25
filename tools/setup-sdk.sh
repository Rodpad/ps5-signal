#!/usr/bin/env bash
# Fetches the PS5 payload SDK at a pinned commit, builds it in the build container into .deps/ and prints its path
# (PS5_PAYLOAD_SDK). Does nothing if that commit is already built.
#
# A commit rather than a release: v0.50, the newest release, knows firmwares up to 14.22 only, and a payload built
# with an SDK that doesn't know the console's firmware stops before main(). This commit adds 14.23, 14.40 and 14.42.
# Git checks the contents against the commit id. Go back to a release once one has them.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
commit=dfcd88c5b30c6afd60a8ee771e46fef23e6a6aa0
url="https://github.com/ps5-payload-dev/sdk.git"
cache="$root/.deps/payload-sdk"
source="$cache/source-$commit"
release="$cache/$commit"

if [[ ! -f $release/.complete ]]; then
    echo "setup-sdk.sh: building the PS5 payload SDK at $commit" >&2
    rm -rf "$source" "$release"
    mkdir -p "$source" "$release"
    git -C "$source" init -q
    git -C "$source" fetch -q --depth 1 "$url" "$commit" >&2
    git -C "$source" checkout -q --detach FETCH_HEAD
    [[ $(git -C "$source" rev-parse HEAD) == "$commit" ]]
    "$root/docker/run.sh" "make -C '$source' LLVM_CONFIG=llvm-config-18 DESTDIR='$release' install" >&2
    [[ -f $release/toolchain/prospero.mk ]]
    touch "$release/.complete"
fi
echo "$release"
