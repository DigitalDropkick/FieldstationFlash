#!/bin/sh
set -eu
cd -P -- "$(dirname -- "$0")"
if [ "$(uname -m)" != x86_64 ]; then
    echo 'The VM needs x86-64 Linux. Open 1-Tools-Linux.html for offline tools.'
    exit 1
fi
bin=Tools/VM-Chooser/linux-amd64
if ! printf '%s  %s\n' '03849f1d3f4fa3f670e24ef91c253917ff19045b3492c772de663ab204530845' "$bin" | sha256sum -c - >/dev/null; then
    echo 'Check the VM launcher on the Acer before running it.'
    exit 1
fi
if ! test -x "$bin"; then
    echo 'This host does not permit execution from this drive. Open 1-Tools-Linux.html.'
    exit 1
fi
exec "./$bin" --drive "$PWD" "$@"
