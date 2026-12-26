#!/bin/sh
set -eu
cd -P -- "$(dirname -- "$0")"
case "$(uname -m)" in
  arm64) bin=Tools/VM-Chooser/darwin-arm64; expected=64d1fa344114ffa0108cfe1c1491018c69d661b9a8c6ab961fc55c9922ab9ddb ;;
  x86_64) bin=Tools/VM-Chooser/darwin-amd64; expected=3e73bff6928ac491a86de29769b1fc6cf1d9c1e74feca666062a6395b170c212 ;;
  *) echo 'Open 1-Tools-Mac.html for the offline library.'; exit 1 ;;
esac
printf '%s  %s\n' "$expected" "$bin" | /usr/bin/shasum -a 256 -c - >/dev/null
exec "./$bin" --drive "$PWD" "$@"
