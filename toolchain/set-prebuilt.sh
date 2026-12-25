#!/bin/bash
# Point toolchain/PREBUILT (and toolchain/gcc16/PREBUILT, if its tarball was
# made) at the tarballs toolchain/package.sh and toolchain/gcc16/package.sh
# put in out/, as release vVERSION's assets on GitHub:
#   toolchain/set-prebuilt.sh VERSION
#
# Copyright (c) 2026 Andrew Youll. MIT licence.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd); cd "$ROOT"
V=${1:?usage: $0 VERSION}
OWNER=${OWNER:-adyoull}
set1() {  # PREBUILT-file tarball
  local f=out/$2
  [ -f "$f.sha256" ] || { echo "set-prebuilt.sh: no $f.sha256" >&2; return 1; }
  local sum; sum=$(cut -d' ' -f1 "$f.sha256")
  awk -v l="$2 $sum https://github.com/$OWNER/riscos-crossdev/releases/download/v$V/$2" \
    '/^riscos-crossdev-toolchain-/ {print l; next} {print}' "$1" > "$1.new" && mv "$1.new" "$1"
  echo "$1: $2 $sum"
}
set1 toolchain/PREBUILT "riscos-crossdev-toolchain-$V-x86_64-linux.tar.xz"
if [ -f "out/riscos-crossdev-toolchain-gcc16-$V-x86_64-linux.tar.xz.sha256" ]; then
  set1 toolchain/gcc16/PREBUILT "riscos-crossdev-toolchain-gcc16-$V-x86_64-linux.tar.xz"
fi
