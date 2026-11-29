#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
#
# Fetch the pinned CI linters (actionlint, zizmor) into .tools/bin/ and check each SHA-256
# against scripts/ci/ci-tools.lock before anything is unpacked or run. Linux only (CI runners).
# The course tools (jar, JDK, gitleaks) come from scripts/get-tools.sh and tools.lock.
#
#   scripts/ci/get-ci-tools.sh [actionlint] [zizmor]     (no argument: both)
#
# Needs curl or wget, tar, and sha256sum or shasum.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
lockfile="$here/ci-tools.lock"
bin="$root/.tools/bin"

die() { echo "get-ci-tools: $*" >&2; exit 2; }
lock() {
  v=$(sed -n "s/^$1[[:space:]]*=[[:space:]]*//p" "$lockfile" | head -n 1)
  [ -n "$v" ] || die "ci-tools.lock has no $1"
  printf '%s' "$v"
}
sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d ' ' -f 1
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d ' ' -f 1
  else die "need sha256sum or shasum"; fi
}
fetch() {
  if command -v curl >/dev/null 2>&1; then curl -fsSL --retry 3 --proto '=https' --tlsv1.2 -o "$2" "$1"
  elif command -v wget >/dev/null 2>&1; then wget -q --https-only -O "$2" "$1"
  else die "need curl or wget"; fi
}
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64|Linux-amd64) plat=linux-x64 ;;
  Linux-aarch64|Linux-arm64) plat=linux-aarch64 ;;
  *) die "no pinned CI linters for $(uname -s) $(uname -m)" ;;
esac

tools=${*:-actionlint zizmor}
mkdir -p "$bin"
for t in $tools; do
  case "$t" in actionlint|zizmor) ;; *) die "unknown tool $t" ;; esac
  url=$(lock "$t.$plat.url") want=$(lock "$t.$plat.sha256")
  dl=$(mktemp -d)
  echo "get-ci-tools: downloading $url"
  fetch "$url" "$dl/archive.tgz" || { rm -rf "$dl"; die "download of $t failed"; }
  got=$(sha256 "$dl/archive.tgz")
  if [ "$got" != "$want" ]; then rm -rf "$dl"; die "$t SHA-256 mismatch: got $got, ci-tools.lock pins $want"; fi
  echo "get-ci-tools:   SHA-256 ok ($want)"
  tar -xzf "$dl/archive.tgz" -C "$dl" "$t"
  mv "$dl/$t" "$bin/$t"
  chmod +x "$bin/$t"
  rm -rf "$dl"
  echo "get-ci-tools: $t $(lock "$t.version") in .tools/bin/"
done
