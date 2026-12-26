#!/usr/bin/env bash
# build-wheel.sh — revert the malicious PyMilvus 3.0.6 commit, build a wheel,
# install it and import it, then compare against the public 3.0.5 wheel.
#
# Usage: bash build-wheel.sh [workdir]
# Requires: curl, tar, patch, python3 with venv, network for build deps and runtime deps.
#
# Note on scope: the revert restores the exact parent commit (pre-incident master).
# It is NOT byte-identical to the 3.0.5 release file — 3.0.5 predates that parent by
# 25 diff lines. Production should pin pymilvus==3.0.5; this build proves the
# malicious change can be isolated and that the reverted tree is importable.

set -u
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
PATCH_FILE="$SCRIPT_DIR/../PATCH/pymilvus-3.0.6-revert-89eb3cd.patch"
COMMIT="89eb3cd11a3fa2ce9c0319c8b5fe64204f0e86be"
PARENT_SHA="57e47daebc380687b0c4c2d2878b84014d3c08d41e31f7b838282bfbfa4e319d"
WORK="${1:-$PWD/build-pymilvus-wheel}"
PY="${PY:-/usr/bin/python3}"

say() { printf '%s\n' "$*"; }

[ -f "$PATCH_FILE" ] || { say "error: patch not found at $PATCH_FILE"; exit 2; }
[ -n "$(command -v "$PY" 2>&1)" ] || { say "error: $PY not found"; exit 2; }

say "workdir: $WORK"
mkdir -p "$WORK"
cd "$WORK" || exit 2

if [ ! -d src ]; then
  say "fetching 3.0.6 source at $COMMIT"
  curl -fsSL -o src.tar.gz "https://codeload.github.com/milvus-io/pymilvus/tar.gz/$COMMIT" || exit 1
  mkdir -p src
  tar -xzf src.tar.gz -C src --strip-components=1
  patch -p1 -d src < "$PATCH_FILE" || exit 1
fi

ACTUAL=$(sha256sum src/pymilvus/__init__.py | awk '{print $1}')
say "reverted __init__.py sha256: $ACTUAL"
if [ "$ACTUAL" != "$PARENT_SHA" ]; then
  say "error: revert did not reach the parent blob"
  exit 1
fi
say "match: OK (parent commit $PARENT_SHA)"

if [ ! -x venv/bin/pip ]; then
  say "creating venv"
  "$PY" -m venv venv || exit 1
fi
VPIP="$WORK/venv/bin/pip"
VPY="$WORK/venv/bin/python"

say "installing build backend"
"$VPIP" install -q --upgrade pip
"$VPIP" install -q hatchling setuptools_scm 'vcs-versioning<2' wheel || exit 1

say "building wheel (version forced to 3.0.6: no .git in the tarball)"
( cd src && SETUPTOOLS_SCM_PRETEND_VERSION=3.0.6 "$VPIP" wheel . --no-deps -w "$WORK/dist" ) || exit 1
WHEEL=$(ls dist/pymilvus-3.0.6-*.whl 2>/dev/null | tail -1)
[ -n "$WHEEL" ] || { say "error: no wheel produced"; exit 1; }
say "wheel: $WHEEL ($(wc -c < "$WHEEL") bytes)"
WHEEL_SHA=$(unzip -p "$WHEEL" pymilvus/__init__.py | sha256sum | awk '{print $1}')
say "wheel __init__.py sha256: $WHEEL_SHA"
[ "$WHEEL_SHA" = "$PARENT_SHA" ] || { say "error: wheel content differs from the reverted tree"; exit 1; }

say "installing wheel plus runtime dependencies"
"$VPIP" install -q "$WHEEL" grpcio protobuf python-dotenv pandas cachetools requests dnspython || exit 1

say "import check (from a neutral cwd)"
cd "$WORK" || exit 1
"$VPY" -c "import pymilvus; p=pymilvus.__file__; s=open(p).read(); print('path:', p); print('version:', pymilvus.__version__); print('malicious URL present:', '131.162.125.176' in s)" || exit 1

say "reference: public 3.0.5 wheel"
mkdir -p ref305
"$VPIP" download -q --no-deps "pymilvus==3.0.5" -d ref305 || exit 1
R305=$(ls ref305/pymilvus-3.0.5-*.whl 2>/dev/null | tail -1)
if [ -n "$R305" ]; then
  SHA305=$(unzip -p "$R305" pymilvus/__init__.py | sha256sum | awk '{print $1}')
  say "3.0.5 __init__.py sha256: $SHA305"
  say "identical to parent: $([ "$SHA305" = "$PARENT_SHA" ] && echo yes || echo no)"
  say "The two differ: 3.0.5 predates the parent commit. The revert removes the"
  say "malicious change; it does not reconstruct the 3.0.5 release. Pin 3.0.5."
fi
