#!/bin/bash
# Move the version mentions to a new toolchain release, after
# toolchain/deps-hook.sh has put a new UnixLib in toolchain/SOURCES:
#   toolchain/bump-release.sh NEW_VERSION        e.g. 1.20
# The old release is the one toolchain/PREBUILT names; the old UnixLib is
# the one README.md names; the new one is toolchain/SOURCES'. It changes
# README.md, toolchain/build.sh's heading, docs/{SETUP,CI,PI-TESTING,GCC16}.md
# and .riscos-deps, and adds a CHANGELOG.md section (once). Run by
# .github/workflows/toolchain-release.yml; it can be run by hand too.
#
# Copyright (c) 2026 Andrew Youll. MIT licence.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd); cd "$ROOT"
NEW=${1:?usage: $0 NEW_VERSION}
OLD=$(grep -v '^#' toolchain/PREBUILT | grep . | sed -E 's/^riscos-crossdev-toolchain-([0-9.]+)-.*/\1/')
OLDUL=$(sed -nE 's/.*with UnixLib ([0-9.]+), built from source.*/\1/p' README.md)
NEWUL=$(sed -nE 's/^unixlib-riscos-([0-9.]+)\.diff .*/\1/p' toolchain/SOURCES)
[ -n "$OLD" ] && [ -n "$OLDUL" ] && [ -n "$NEWUL" ] || { echo "bump-release.sh: can't read the old release ($OLD), old UnixLib ($OLDUL) or new UnixLib ($NEWUL)" >&2; exit 1; }
[ "$OLD" != "$NEW" ] || { echo "bump-release.sh: $NEW is already the release toolchain/PREBUILT names" >&2; exit 1; }
q() { printf '%s' "$1" | sed 's/\./\\./g'; }
o=$(q "$OLD"); ou=$(q "$OLDUL")
sed -i -e "s/UnixLib $ou, built from source/UnixLib $NEWUL, built from source/" \
       -e "s/(tag v$ou;/(tag v$NEWUL;/" README.md
sed -i "4s/UnixLib $ou,/UnixLib $NEWUL,/" toolchain/build.sh
sed -i -e "s/git clone -b v$o /git clone -b v$NEW /" \
       -e "s/toolchain-$o-x86_64/toolchain-$NEW-x86_64/g" \
       -e "s/toolchain-gcc16-$o-x86_64/toolchain-gcc16-$NEW-x86_64/g" \
       -e "s/riscos-toolchain-$o\$/riscos-toolchain-$NEW/" docs/SETUP.md
sed -i "s/riscos-crossdev v$o\$/riscos-crossdev v$NEW/" docs/CI.md
sed -i "s/riscos-unixlib v$ou release/riscos-unixlib v$NEWUL release/" docs/PI-TESTING.md
sed -i "s/(riscos-unixlib $ou)/(riscos-unixlib $NEWUL)/" docs/GCC16.md
awk -v t="v$NEWUL" '$1 == "riscos-unixlib" {$2 = t} {print}' .riscos-deps > .riscos-deps.new && mv .riscos-deps.new .riscos-deps
if ! grep -q "^## $NEW\$" CHANGELOG.md; then
  python3 - "$NEW" "$OLD" "$NEWUL" "$OLDUL" <<'PY'
import sys
new, old, ul, oul = sys.argv[1:]
p = 'CHANGELOG.md'; s = open(p).read()
entry = f"""## {new}

- **A new toolchain, {new}, with UnixLib {ul}** (was {oul}), from
  riscos-unixlib: see its
  [release notes](https://github.com/adyoull/riscos-unixlib/releases/tag/v{ul}).
  Rebuild to pick it up; everything links unchanged.
- **The optional GCC 16 toolchain, {new},** is rebuilt against UnixLib {ul}.

"""
i = s.index(f"## {old}\n")
open(p, 'w').write(s[:i] + entry + s[i:])
PY
fi
# Every mention moved?
left=$(grep -n "UnixLib $ou, built\|tag v$ou;\|-b v$o \|toolchain-$o-x86\|riscos-crossdev v$o\$\|riscos-unixlib v$ou release\|(riscos-unixlib $ou)" \
  README.md docs/SETUP.md docs/CI.md docs/PI-TESTING.md docs/GCC16.md || true)
[ -z "$left" ] || { echo "bump-release.sh: still names $OLD / $OLDUL:"; echo "$left"; exit 1; } >&2
echo "release $OLD -> $NEW, UnixLib $OLDUL -> $NEWUL"
