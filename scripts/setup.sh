#!/usr/bin/env bash
# Gets the engine and imports your own Silver ROM, so the mods can be tested.
# usage: scripts/setup.sh "/path/to/Pokemon - Silver Version.gbc"
# Needs (Debian/Ubuntu): git python3 python3-pil python3-numpy perl love luajit xvfb
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ROM="${1:?give the path of your own English Pokemon Silver ROM}"
ROM="$(cd "$(dirname "$ROM")" && pwd)/$(basename "$ROM")"
E="$ROOT/.engine"; mkdir -p "$E/run"; chmod 700 "$E/run"
for c in git python3 perl love luajit xvfb-run; do command -v $c >/dev/null || { echo "missing: $c" >&2; exit 1; }; done
get() { [ -d "$E/$1" ] || git -c advice.detachedHead=false clone -q --depth 1 -b "$3" "$2" "$E/$1"; }
get gen1recomp https://github.com/bryanthaboi/gen1recomp "${ENGINE_VERSION:-v0.4.18}"
get modern-ui-suite https://github.com/piftee/gen1recomp-modern-ui-suite "${SUITE_VERSION:-v0.1.44}"
cd "$E/gen1recomp"
XDG_RUNTIME_DIR="$E/run" xvfb-run -a tools/reimport.sh silver --identity "${IDENTITY:-silvermods}" --rom "$ROM"
# test.sh empties the mods and saves of a folder only when it finds this mark
touch "${XDG_DATA_HOME:-$HOME/.local/share}/love/${IDENTITY:-silvermods}/.silver-mods-test"
