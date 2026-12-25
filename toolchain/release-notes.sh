#!/bin/bash
# Write out/RELEASE-NOTES-VERSION.md, the GitHub release text of a release
# made for a new UnixLib (toolchain-release.yml):
#   toolchain/release-notes.sh VERSION [UNIXLIB_NOTES]
# UNIXLIB_NOTES: a file holding riscos-unixlib's own release text, quoted
# in full. The UnixLib is toolchain/SOURCES'.
#
# Copyright (c) 2026 Andrew Youll. MIT licence.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd); cd "$ROOT"
V=${1:?usage: $0 VERSION [UNIXLIB_NOTES]}; NOTES=${2:-}
UL=$(sed -nE 's/^unixlib-riscos-([0-9.]+)\.diff .*/\1/p' toolchain/SOURCES)
mkdir -p out
{
  echo "## riscos-crossdev $V"
  echo
  echo "### UnixLib $UL"
  echo
  echo "The toolchain is built with [riscos-unixlib $UL](https://github.com/adyoull/riscos-unixlib/releases/tag/v$UL). Rebuild to pick it up; everything links unchanged. Every object's code in the toolchain's \`libunixlib.a\` matches the release's own."
  if [ -n "$NOTES" ] && [ -s "$NOTES" ]; then
    echo
    echo "<details><summary>UnixLib $UL's release notes</summary>"
    echo
    sed 's/^#/###/' "$NOTES"
    echo
    echo "</details>"
  fi
  echo
  echo "### The optional GCC 16 toolchain"
  echo "\`riscos-crossdev-toolchain-gcc16-$V-x86_64-linux.tar.xz\` is on this release too, built against UnixLib $UL. GCC 10.2 stays the default."
  echo
  echo "### Tested"
  echo "- Built from source on GitHub (\`toolchain-release.yml\`)."
  echo "- \`make check\` passes with both toolchains, and in a clean clone with the prebuilt tarball."
  echo "- RISC OS: see the pull request that released it."
  echo
  echo "Support is as-is, at the maintainer's own pace; report problems in GitHub Issues. Written with Claude as a coding assistant; Andrew Youll directs the work and tests on a Raspberry Pi 4."
} > "out/RELEASE-NOTES-$V.md"
echo "out/RELEASE-NOTES-$V.md"
