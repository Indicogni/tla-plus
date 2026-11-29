#!/bin/sh
# SPDX-License-Identifier: MIT
# The compiled engine is cached in .tools/engine/<checksum of scripts/Tla.java>/. A new build is
# compiled in a private folder and renamed into place, so a run never loads classes from a folder
# that another run is deleting or rewriting. Folders of older sources are pruned after a day.
d=$(cd "$(dirname "$0")" && pwd); j=${TLA_JAVA:-java}; e="$d/.tools/engine"; jc="$(dirname "$(command -v "$j" || echo "$j")")/javac"
k=$(cksum < "$d/scripts/Tla.java" | tr -s ' ' '-'); c="$e/$k"
if [ -x "$jc" ] && [ ! -f "$c/Tla.class" ]; then
  t="$e/.build-$$"; rm -rf "$t"
  if mkdir -p "$t" && "$jc" -nowarn -d "$t" "$d/scripts/Tla.java" >/dev/null 2>&1 && [ ! -e "$c" ]; then mv "$t" "$c" 2>/dev/null; fi
  rm -rf "$t" "$c/.build-$$"
  find "$e" -mindepth 1 -maxdepth 1 -type d ! -name "$k" -mtime +0 -exec rm -rf {} + 2>/dev/null
fi
if [ -f "$c/Tla.class" ]; then exec "$j" -Dtla.root="$d" -cp "$c" Tla "$@"; else exec "$j" -Dtla.root="$d" "$d/scripts/Tla.java" "$@"; fi
