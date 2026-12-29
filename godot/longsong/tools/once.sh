#!/bin/bash
# COMPILE AND BUILD zones of Longsong headless, say what went wrong, and end (about ten seconds).
#     bash godot/longsong/tools/once.sh hall [--heavy] [more of longsong.gd's own arguments]
# Ends with 1 on any script or shader error. The whole log: $TMPDIR/longsong_once_<zones>.txt
Z=$1; shift
cd "$(dirname "$0")/../../.." || exit 2
L="${TMPDIR:-/tmp}/longsong_once_${Z//,/_}.txt"
python3 tools/harness.py lock --desc "longsong: compile $Z" --priority --lane auto --stall 5 -- godot --headless --path godot res://longsong.tscn -- --zones="$Z" --no-gi --no-crowd --once "$@" > "$L" 2>&1
grep -v "^$" "$L" | grep -v "^harness: lane\|RID alloc\|PagedAlloc\|Leaked instance\|ObjectDB\|still in use at exit\|~Dependency\|cleanup (core\|clear (core\|^Godot Engine" | cut -c1-330 | awk '!seen[$0]++' | head -${LINES_MAX:-60}
if grep -q "SCRIPT ERROR\|SHADER ERROR\|Parse Error" "$L"; then echo "== errors"; exit 1; fi
echo "== clean"
