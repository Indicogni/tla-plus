#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
#
# Fetch the pinned tools into .tools/ and check every SHA-256 against tools.lock.
# Nothing is executed from a download before its checksum matches.
#
#   scripts/get-tools.sh                      tla2tools.jar into .tools/
#   scripts/get-tools.sh --jdk                also Temurin JDK 21 into .tools/jdk/
#   scripts/get-tools.sh --gitleaks           also gitleaks into .tools/bin/ (CI)
#   scripts/get-tools.sh --telemetry-opt-out  also write NO_STATISTICS to ~/.tlaplus/esc.txt
#
# Needs curl or wget, tar, and one of sha256sum, shasum or openssl.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
tools="$root/.tools"
lockfile="$root/tools.lock"

want_jdk=0 want_gitleaks=0 want_optout=0
for arg in "$@"; do
  case "$arg" in
    --jdk) want_jdk=1 ;;
    --gitleaks) want_gitleaks=1 ;;
    --telemetry-opt-out) want_optout=1 ;;
    -h|--help) sed -n '5,13p' "$0"; exit 0 ;;
    *) echo "get-tools: unknown option $arg" >&2; exit 2 ;;
  esac
done

die() { echo "get-tools: $*" >&2; exit 2; }

lock() {
  v=$(sed -n "s/^$1[[:space:]]*=[[:space:]]*//p" "$lockfile" | head -n 1)
  [ -n "$v" ] || die "tools.lock has no $1"
  printf '%s' "$v"
}

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d ' ' -f 1
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d ' ' -f 1
  elif command -v openssl >/dev/null 2>&1; then openssl dgst -sha256 "$1" | sed 's/.*= *//'
  else die "need sha256sum, shasum or openssl"
  fi
}

fetch() { # url dest
  if command -v curl >/dev/null 2>&1; then curl -fsSL --retry 3 --proto '=https' --tlsv1.2 -o "$2" "$1"
  elif command -v wget >/dev/null 2>&1; then wget -q --https-only -O "$2" "$1"
  else die "need curl or wget"
  fi
}

# fetch_verified <sha256> <dest> <url>...: try each URL; keep the first download whose checksum matches.
fetch_verified() {
  want=$1 dest=$2; shift 2
  tmp="$dest.part"
  for url in "$@"; do
    rm -f "$tmp"
    echo "get-tools: downloading $url"
    if ! fetch "$url" "$tmp"; then echo "get-tools:   download failed, trying the next source" >&2; continue; fi
    got=$(sha256 "$tmp")
    if [ "$got" = "$want" ]; then mv "$tmp" "$dest"; echo "get-tools:   SHA-256 ok ($want)"; return 0; fi
    echo "get-tools:   SHA-256 mismatch: got $got, tools.lock pins $want; discarded" >&2
  done
  rm -f "$tmp"
  return 1
}

platform() {
  os=$(uname -s) arch=$(uname -m)
  case "$os" in Linux) os=linux ;; Darwin) os=mac ;; *) die "no pinned download for $os; install Java 21 yourself and set TLA_JAVA" ;; esac
  case "$arch" in x86_64|amd64) arch=x64 ;; aarch64|arm64) arch=aarch64 ;; *) die "no pinned download for $arch" ;; esac
  printf '%s-%s' "$os" "$arch"
}

mkdir -p "$tools"

# --- tla2tools.jar ---
jar="$tools/tla2tools.jar"
jar_sha=$(lock tla2tools.sha256)
if [ -f "$jar" ] && [ "$(sha256 "$jar")" = "$jar_sha" ]; then
  echo "get-tools: tla2tools.jar already present and verified"
else
  rm -f "$jar"
  fetch_verified "$jar_sha" "$jar" "$(lock tla2tools.url)" "$(lock tla2tools.upstream)" \
    || die "no source served a tla2tools.jar matching tools.lock. The upstream asset is rolling; the course mirror is the stable source. See TOOLS-PROVENANCE.md."
fi

# --- Temurin JDK 21 ---
if [ "$want_jdk" = 1 ]; then
  p=$(platform)
  url=$(lock "jdk.$p.url") sum=$(lock "jdk.$p.sha256")
  if [ -x "$tools/jdk/bin/java" ] && [ -f "$tools/jdk/.sha256" ] && [ "$(cat "$tools/jdk/.sha256")" = "$sum" ]; then
    echo "get-tools: JDK $(lock jdk.version) already present"
  else
    archive="$tools/jdk.tar.gz"
    fetch_verified "$sum" "$archive" "$url" || die "the JDK download did not match tools.lock"
    rm -rf "$tools/jdk" "$tools/jdk.unpack"
    mkdir -p "$tools/jdk.unpack"
    tar -xzf "$archive" -C "$tools/jdk.unpack"
    top=$(find "$tools/jdk.unpack" -mindepth 1 -maxdepth 1 -type d | head -n 1)
    if [ -d "$top/Contents/Home" ]; then mv "$top/Contents/Home" "$tools/jdk"; else mv "$top" "$tools/jdk"; fi
    rm -rf "$tools/jdk.unpack" "$archive"
    printf '%s' "$sum" > "$tools/jdk/.sha256"
    echo "get-tools: JDK $(lock jdk.version) unpacked into .tools/jdk/"
  fi
  echo "get-tools: use it with: export TLA_JAVA=\"$tools/jdk/bin/java\""
fi

# --- gitleaks (CI) ---
if [ "$want_gitleaks" = 1 ]; then
  p=$(platform)
  url=$(lock "gitleaks.$p.url") sum=$(lock "gitleaks.$p.sha256")
  mkdir -p "$tools/bin"
  archive="$tools/gitleaks.tar.gz"
  fetch_verified "$sum" "$archive" "$url" || die "the gitleaks download did not match tools.lock"
  tar -xzf "$archive" -C "$tools/bin" gitleaks
  rm -f "$archive"
  chmod +x "$tools/bin/gitleaks"
  echo "get-tools: gitleaks $(lock gitleaks.version) in .tools/bin/"
fi

# --- TLC telemetry opt-out (dev container and CI; START.md explains it) ---
if [ "$want_optout" = 1 ]; then
  mkdir -p "$HOME/.tlaplus"
  printf 'NO_STATISTICS\n' > "$HOME/.tlaplus/esc.txt"
  echo "get-tools: wrote NO_STATISTICS to ~/.tlaplus/esc.txt"
fi

echo "get-tools: done. Next: ./tla doctor"
