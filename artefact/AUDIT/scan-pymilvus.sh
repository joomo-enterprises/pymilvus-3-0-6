#!/usr/bin/env bash
# scan-pymilvus.sh — find PyMilvus 3.0.6 / 3.1.0rc122 in manifests and installed metadata.
#
# Usage: scan-pymilvus.sh [paths…]   (default: current directory)
#        scan-pymilvus.sh --cache    also list pip cache entries mentioning pymilvus
#
# Read-only. Exit 0 = nothing found, 1 = affected version found.

set -u
EXIT=0
CACHE=0
PATHS=""
say() { printf '%s\n' "$*"; }

for a in "$@"; do
  case "$a" in
    --cache) CACHE=1 ;;
    *) PATHS="$PATHS $a" ;;
  esac
done
[ -z "$PATHS" ] && PATHS="."

say "PyMilvus compromise scan — 3.0.6 / 3.1.0rc122"
say ""

found() {
  say "  $1"
  EXIT=1
}

say "manifests:"
n=0
for f in $(find $PATHS -maxdepth 6 \( -name 'requirements*.txt' -o -name 'constraints*.txt' -o -name 'poetry.lock' -o -name 'Pipfile.lock' -o -name 'uv.lock' -o -name 'pyproject.toml' -o -name 'setup.py' -o -name 'setup.cfg' \) -type f 2>&1); do
  hit=$(grep -n -E 'pymilvus[^#]*3\.(0\.6|1\.0rc122)|"pymilvus"[^}]*3\.(0\.6|1\.0rc122)' "$f" 2>&1)
  if [ -n "$hit" ]; then found "$f"; printf '%s\n' "$hit" | sed 's/^/      /'; fi
  n=$((n + 1))
done
[ "$n" -eq 0 ] && say "  no manifest files under: $PATHS"
[ "$EXIT" -eq 0 ] && say "  no affected pins in $n manifest(s)"
say ""

say "installed metadata (dist-info):"
m=0
for d in $(find $PATHS -maxdepth 7 -type d -name 'pymilvus-*.dist-info' 2>&1); do
  m=$((m + 1))
  case "$d" in
    *pymilvus-3.0.6.dist-info*|*pymilvus-3.1.0rc122.dist-info*) found "$d" ;;
    *) say "  present: $d" ;;
  esac
done
[ "$m" -eq 0 ] && say "  none found"
say ""

if [ "$CACHE" -eq 1 ]; then
  say "pip cache:"
  if [ -n "$(command -v pip 2>&1)" ] || [ -n "$(command -v pip3 2>&1)" ]; then
    pip_bin="pip"; [ -n "$(command -v pip 2>&1)" ] || pip_bin="pip3"
    out=$("$pip_bin" cache list 2>&1 | grep -i pymilvus)
    case "$out" in
      '') say "  no pymilvus wheels in cache" ;;
      *) printf '%s\n' "$out" | sed 's/^/  /'; EXIT=1 ;;
    esac
  else
    say "  pip not available"
  fi
  say ""
fi

say "Remediation: pin pymilvus==3.0.5, rebuild environments from clean caches,"
say "rotate cloud/SCM/AI-tool credentials reachable from affected processes."
exit "$EXIT"
