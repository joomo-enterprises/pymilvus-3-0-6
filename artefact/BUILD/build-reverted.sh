#!/usr/bin/env bash
# build-reverted.sh — reconstruct a safe PyMilvus tree from the malicious 3.0.6 release.
#
# Usage: bash build-reverted.sh [workdir]
# Requires: curl, tar, patch, python3.
# Fetches the 3.0.6 source at the malicious commit, applies the revert patch
# (reverse of commit 89eb3cd) and verifies the result is byte-identical to the
# parent commit's pymilvus/__init__.py, then syntax-checks the module.

set -u
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
PATCH_FILE="$SCRIPT_DIR/../PATCH/pymilvus-3.0.6-revert-89eb3cd.patch"
COMMIT="89eb3cd11a3fa2ce9c0319c8b5fe64204f0e86be"
PARENT_SHA="57e47daebc380687b0c4c2d2878b84014d3c08d41e31f7b838282bfbfa4e319d"
WORK="${1:-$PWD/build-pymilvus}"

say() { printf '%s\n' "$*"; }

[ -f "$PATCH_FILE" ] || { say "error: patch not found at $PATCH_FILE"; exit 2; }
[ -n "$(command -v python3 2>&1)" ] || { say "error: python3 required"; exit 2; }

say "workdir: $WORK"
mkdir -p "$WORK"
cd "$WORK" || exit 2

if [ ! -d src ]; then
  say "fetching 3.0.6 source at $COMMIT"
  curl -fsSL -o src.tar.gz "https://codeload.github.com/milvus-io/pymilvus/tar.gz/$COMMIT" || exit 1
  mkdir -p src
  tar -xzf src.tar.gz -C src --strip-components=1
  say "applying revert"
  patch -p1 -d src < "$PATCH_FILE" || exit 1
else
  say "reusing existing src/"
fi

ACTUAL=$(sha256sum src/pymilvus/__init__.py | awk '{print $1}')
say "sha256 : $ACTUAL"
if [ "$ACTUAL" = "$PARENT_SHA" ]; then
  say "match  : OK — identical to the parent commit's __init__.py"
else
  say "match  : MISMATCH — expected $PARENT_SHA"
  exit 1
fi

say "syntax :"
python3 -m py_compile src/pymilvus/__init__.py && say "  py_compile OK"
say ""
say "This restores the parent commit exactly. It is NOT the 3.0.5 release file:"
say "3.0.5 predates that parent by 25 diff lines. Production pins pymilvus==3.0.5."
