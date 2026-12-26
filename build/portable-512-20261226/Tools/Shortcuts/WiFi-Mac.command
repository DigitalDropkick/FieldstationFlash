#!/bin/sh
set -eu
cd -P -- "$(dirname -- "$0")/../.."
exec "./1-START-Mac.command"
