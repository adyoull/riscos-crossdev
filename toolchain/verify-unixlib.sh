#!/bin/bash
# Check that the toolchain's libunixlib.a is the released UnixLib: the same
# objects, and the same code in each (objdump -d; the archives themselves
# differ in dates and paths).
#   toolchain/verify-unixlib.sh RELEASE_LIBUNIXLIB_A
# RELEASE_LIBUNIXLIB_A: the libunixlib.a from riscos-unixlib's release.
#
# Copyright (c) 2026 Andrew Youll. MIT licence.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/../env.sh"
REL=$(cd "$(dirname "${1:?usage: $0 RELEASE_LIBUNIXLIB_A}")" && pwd)/$(basename "$1")
B=$RISCOS_TOOLCHAIN/bin/arm-riscos-gnueabihf
OURS=$RISCOS_TOOLCHAIN/arm-riscos-gnueabihf/lib/libunixlib.a
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
mkdir "$W/a" "$W/b"
(cd "$W/a" && "$B-ar" x "$OURS"); (cd "$W/b" && "$B-ar" x "$REL")
if ! diff <(ls "$W/a") <(ls "$W/b") >/dev/null; then
  echo "WRONG: the objects differ from the release's:"; diff <(ls "$W/a") <(ls "$W/b") | head -20; exit 1
fi
n=0; bad=0
for f in "$W"/a/*.o; do
  n=$((n+1)); o=$W/b/$(basename "$f")
  cmp -s "$f" "$o" && continue
  if ! cmp -s <("$B-objdump" -d "$f" | tail -n +3) <("$B-objdump" -d "$o" | tail -n +3); then
    echo "WRONG: different code in $(basename "$f")"; bad=$((bad+1))
  fi
done
[ "$bad" = 0 ] || exit 1
echo "libunixlib.a: the release's code, in all $n objects"
