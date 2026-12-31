#!/usr/bin/env bash
# Plays one test script in the real engine.
# usage: scripts/test.sh <mod>/<test> [other mods to switch on...]
#        scripts/test.sh none [mods...]      just start the game with these mods
# A mod is a folder name in mods/, the path of an unpacked mod, or "suite" for Modern UI Suite.
# Pictures and the full log go to .engine/shots/<mod>-<test>/, with -IDENTITY added if you set one.
# KEEP=1 keeps the saves of the test before. LIMIT=seconds (120), SPEED=times (50), IDENTITY=save folder (silvermods).
# Run two tests at once only with a different IDENTITY each.
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[ $# -ge 1 ] || { sed -n '2,9p' "$0"; exit 2; }
if [ "$1" = none ]; then MOD=""; TEST=none; else MOD="${1%%/*}"; TEST="${1#*/}"; fi; shift
E="$ROOT/.engine"; ID="${IDENTITY:-silvermods}"
HOMEDIR="${XDG_DATA_HOME:-$HOME/.local/share}/love/$ID"
[ -d "$HOMEDIR/silver" ] || { echo "run scripts/setup.sh first (no $HOMEDIR/silver)" >&2; exit 1; }
DRIVER="$ROOT/mods/$MOD/tests/$TEST.lua"
[ "$TEST" != none ] || DRIVER="$ROOT/scripts/start.lua"
[ -f "$DRIVER" ] || { echo "no $DRIVER" >&2; exit 1; }
[ -f "$HOMEDIR/.silver-mods-test" ] || { echo "$HOMEDIR was not made by scripts/setup.sh; not touching it" >&2; exit 1; }
rm -rf "$HOMEDIR/mods"
[ -n "${KEEP:-}" ] || rm -rf "$HOMEDIR/saves" "$HOMEDIR/mod_storage" "$HOMEDIR"/save_silver*
mkdir -p "$HOMEDIR/mods"
for m in ${MOD:+"$MOD"} "$@"; do
  if [ "$m" = suite ]; then cp -r "$E/modern-ui-suite" "$HOMEDIR/mods/modern_ui_suite"; continue; fi
  case "$m" in */*) src="$m";; *) src="$ROOT/mods/$m/src";; esac
  id="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["id"])' "$src/manifest.json")"
  cp -r "$src" "$HOMEDIR/mods/$id"
done
SHOTS="$E/shots/${MOD:-start}-$TEST"; [ "$ID" = silvermods ] || SHOTS="$SHOTS-$ID"; rm -rf "$SHOTS"; mkdir -p "$SHOTS"
export MOD_SRC="$ROOT/mods/$MOD/src" XDG_RUNTIME_DIR="$E/run"
cd "$E/gen1recomp"
set +e
RUN_DRIVER_LIMIT="${LIMIT:-120}" POKEPORT_SPEED="${SPEED:-50}" \
  xvfb-run -a -s "-screen 0 1280x1400x24" tools/run_driver.sh silver "$ID" "$DRIVER" "$SHOTS" >"$SHOTS/log.txt" 2>&1
code=$?
grep -v "ALSA\|_snd" "$SHOTS/log.txt" | tail -"${LINES_SHOWN:-40}"
exit $code
