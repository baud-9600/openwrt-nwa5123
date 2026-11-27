#!/bin/sh
# Fetch OpenWrt at the pinned commit and apply the NWA5123-AC patches.
#
#   ./scripts/build.sh                 # into ./openwrt
#   ./scripts/build.sh /path/to/tree
#
# Then configure and build the image (feeds + menuconfig) as described in the
# README.
set -eu

here=$(cd -- "$(dirname -- "$0")/.." && pwd)
target=${1:-$here/openwrt}
commit=b2ea590e51025af83952e9752b79fe81ba624729

if [ -d "$target/.git" ]; then
    git -C "$target" fetch -q --depth 1 origin "$commit"
    git -C "$target" checkout -q FETCH_HEAD
    git -C "$target" checkout -q -- .
    git -C "$target" clean -qfd
else
    git init -q "$target"
    git -C "$target" remote add origin https://github.com/openwrt/openwrt.git
    git -C "$target" fetch -q --depth 1 origin "$commit"
    git -C "$target" checkout -q FETCH_HEAD
fi

for p in "$here"/patches/*.patch; do
    echo "apply $(basename "$p")"
    git -C "$target" apply --whitespace=nowarn "$p"
done

echo
echo "patches applied. next:"
echo "  cd $target"
echo "  ./scripts/feeds update -a && ./scripts/feeds install -a"
echo "  make menuconfig   # Target: Atheros ath79, Subtarget: Generic, Profile: Zyxel NWA5123-AC"
echo "  make -j\$(nproc)"
