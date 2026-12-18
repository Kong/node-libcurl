#!/bin/sh
# download_and_unpack <url> <destination> [<fallback-url> ...]
#
# Tries each URL in order until one downloads and unpacks cleanly.
set -eu

download_and_unpack() {
  first_url="$1"
  dest="$2"
  shift 2
  mkdir -p "$dest"
  tmp="$(mktemp)"
  for url in "$first_url" "$@"; do
    if curl -fsSL --retry 1 --retry-all-errors --retry-delay 1 --connect-timeout 20 --max-time 600 \
      -o "$tmp" "$url" \
      && tar tzf "$tmp" >/dev/null 2>&1 \
      && tar xzf "$tmp" -C "$dest"; then
      rm -f "$tmp"
      return 0
    fi
    echo "download failed from $url, trying next mirror" >&2
    rm -f "$tmp"
  done
  echo "all download mirrors failed" >&2
  return 1
}

if [ "${1:-}" != "--source-only" ]; then
  download_and_unpack "$@"
fi
