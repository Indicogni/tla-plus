#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
#
# One shard of `./tla check --all` (AUTHORING §10, specs.yml), with --all's exact semantics.
#
#   scripts/ci/specs-shard.sh --matrix        print the shard list as JSON for a workflow matrix
#   scripts/ci/specs-shard.sh <shard>         check one shard: NN (a chapter), checkpoints, capstones or drills
#
# How: the engine's --root option points ./tla at another course root while the jar, tools.lock
# and generated/tlc-codes.json still come from this repository. The script copies one shard's
# content folders and their solutions/ mirror into a scratch root and runs `check --all` there, so
# every committed cfg, solution overlay, @goal/@expect pairing, gate reference and hand mutant of
# that shard is checked exactly as an unsharded `./tla check --all` would check it. Folders are
# self-contained (AUTHORING §6), so a shard needs nothing from another shard.
# Then it runs `./tla facts --check --only <prefix>` on the real tree for the same shard.
#
# --matrix fails if any content folder or solutions/ folder would fall outside every shard.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
cd "$root"

shards() {
  for d in chapters/*/; do
    d=${d%/}; n=${d#chapters/}
    case "$n" in [0-9][0-9]-*) printf '%s\n' "${n%%-*}" ;; *) echo "specs-shard: chapters/$n is not an NN-slug folder and belongs to no shard" >&2; return 1 ;; esac
  done
  for top in checkpoints capstones drills; do [ -d "$top" ] && printf '%s\n' "$top"; done
  return 0
}

if [ "${1:-}" = "--matrix" ]; then
  list=$(shards)
  # Every solutions/ top-level folder must mirror a shard.
  for s in solutions/*/; do
    s=${s%/}; s=${s#solutions/}
    case "$s" in chapters|checkpoints|capstones|drills) ;; *) echo "specs-shard: solutions/$s belongs to no shard" >&2; exit 1 ;; esac
  done
  for s in solutions/chapters/*/; do
    s=${s%/}; s=${s#solutions/chapters/}
    [ -d "chapters/$s" ] || { echo "specs-shard: solutions/chapters/$s has no chapters/$s" >&2; exit 1; }
  done
  printf '%s\n' "$list" | awk 'BEGIN{printf "["} {printf "%s\"%s\"", (NR>1?",":""), $0} END{print "]"}'
  exit 0
fi

shard=${1:?usage: specs-shard.sh --matrix | <NN|checkpoints|capstones|drills>}
case "$shard" in
  [0-9][0-9]) set -- chapters/"$shard"-*; [ -d "$1" ] || { echo "specs-shard: no chapter $shard" >&2; exit 2; }
              src="$1"; prefix=$shard ;;
  checkpoints|capstones|drills) src=$shard; prefix=$shard ;;
  *) echo "specs-shard: unknown shard $shard" >&2; exit 2 ;;
esac

scratch=${RUNNER_TEMP:-${TMPDIR:-/tmp}}/tla-shard-$shard
rm -rf "$scratch"
mkdir -p "$scratch"
copy() { # copy <repo-relative dir> into the shard root at the same path
  [ -d "$1" ] || return 0
  mkdir -p "$scratch/$(dirname "$1")"
  cp -R "$1" "$scratch/$1"
}
copy "$src"
copy "solutions/$src"
# Keep only what git tracks or would track: drop stray TLC output a local run may have left.
find "$scratch" \( -name states -o -name '*_TTrace_*' -o -name '*.old' -o -name '.tla-out' -o -name __pycache__ \) -prune -exec rm -rf {} + 2>/dev/null || true

echo "specs-shard $shard: ./tla --root <shard copy> check --all"
status=0
./tla --root "$scratch" check --all || status=$?
echo ""
echo "specs-shard $shard: ./tla facts --check --only $prefix"
./tla facts --check --only "$prefix" || status=$?
echo "specs-shard $shard: raw logs are under $scratch/.tla-out/"
exit "$status"
