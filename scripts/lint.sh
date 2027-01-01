#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
shellcheck bin/forge scripts/*.sh
shfmt -i 2 -d bin/forge scripts/*.sh tests/*.bats
