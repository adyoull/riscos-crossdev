#!/bin/bash
# checks/check-old-errno.sh [FILE...]
#
# Code that refers to UnixLib's global `errno` symbol was compiled with
# UnixLib headers from before 5.0.3.13-rc4. From then on <errno.h> makes
# `errno` mean `*__errno_location ()`, each thread's own. Old code still
# works on core 0, but on an MWC worker core it reads core 0's last error
# (UnixLib's 2026-12-03 note: GLib's "Error receiving data: Success").
#
#   checks/check-old-errno.sh LIB.a OBJ.o LIB.so ...
#       Exit 1, naming each one (and, for an archive, each member) that
#       refers to the global errno.
#   checks/check-old-errno.sh
#       The same for every library in the toolchain ($RISCOS_TOOLCHAIN),
#       except libunixlib.a itself, which defines it.
#
# A linked static program can't be checked: the reference is resolved.
# Check the libraries it was linked from. With a UnixLib that has no
# __errno_location (5.0.3.12 and earlier: riscos-crossdev 1.14 and
# earlier), the global is all there is, and the check passes with a note.
#
# Copyright (c) 2026 Andrew Youll. MIT licence.
set -o pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/../env.sh"
T=arm-riscos-gnueabihf
NM=$RISCOS_TOOLCHAIN/bin/$T-nm
[ -x "$NM" ] || { echo "check-old-errno: no toolchain in $RISCOS_TOOLCHAIN" >&2; exit 2; }
if ! grep -q '__errno_location' "$RISCOS_TOOLCHAIN/$T/include/errno.h" 2>/dev/null; then
  echo "ok: this toolchain's UnixLib has only the global errno (before 5.0.3.13-rc4): nothing to check"
  exit 0
fi
files=("$@")
if [ ${#files[@]} = 0 ]; then
  for f in "$RISCOS_TOOLCHAIN/$T"/lib/*.a "$RISCOS_TOOLCHAIN"/lib/gcc/$T/*/*.a; do
    [ -f "$f" ] && [ "$(basename "$f")" != libunixlib.a ] && files+=("$f")
  done
fi
bad=0
for f in "${files[@]}"; do
  case $f in
    *.so|*.so.*) hits=$("$NM" -D --undefined-only "$f" 2>/dev/null | grep -w 'errno$' | sed "s|^|$f: |") ;;
    *) hits=$("$NM" -A --undefined-only "$f" 2>/dev/null | grep ' errno$' | sed 's/: *U errno$//') ;;
  esac
  if [ -n "$hits" ]; then
    echo "WRONG: refers to the global errno (built with UnixLib headers before 5.0.3.13-rc4; on an MWC worker it reads core 0's errno): rebuild it"
    echo "$hits" | sed 's/^/  /'
    bad=1
  fi
done
[ $bad = 0 ] && echo "ok: ${#files[@]} files: none refers to the global errno"
exit $bad
